import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  ButtonHarness,
  InputHarness,
  SwitchHarness,
  the,
  POSTURE_INPUTS,
  setupDevicePosture,
} from '@ember-joinery/test-support'
import WebSettings from 'docs-app/examples/web-settings'
import { phoneFrame, Settings } from 'docs-app/tests/helpers/harnesses/examples/web-settings'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

module('Example | web-settings', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a header, the sub-navigation and a settings page', async function () {
    await render(<template><WebSettings /></template>)
    const shell = new Settings()
    await shell.textOf('header').should.include('Back to app')
    await shell.tagNameOf('sidebar').should.equal('nav')
    await shell.attributeOf('sidebar', 'aria-label').should.equal('Settings')
    await shell
      .read('linkLabels')
      .should.eql(['Profile', 'Account', 'Notifications', 'Billing', 'Team'])
    await shell.read('current').should.equal('Profile')
    await shell.page.read('variant').should.equal('settings')
    await shell.page.read('title').should.equal('Profile')
    await shell.read('sections').should.eql(['Public profile', 'Contact'])
    const name = new InputHarness({ within: shell.page })
    await name.read('label').should.equal('Name')
    await name.read('value').should.equal('Ada Okafor')
    // a wide window has no back button
    await shell.page.styleOf('nav', 'display').should.equal('none')

    await shell.pick('Notifications')
    await shell.read('current').should.equal('Notifications')
    await shell.page.read('title').should.equal('Notifications')
    await shell.read('sections').should.eql(['Email', 'Push', 'Digest'])
    const comments = new SwitchHarness({ within: shell.page })
    await comments.read('label').should.equal('Comments')
    await comments.read('isChecked').should.be.true()
    await comments.toggle()
    await comments.read('isChecked').should.be.false()

    await shell.pick('Team')
    await shell.read('sections').should.eql(['Members', 'Invite'])
    await a11yAudit()
  })

  test('on a phone: the list of sections, then one page with a back button', async function () {
    const page = await phoneFrame('web-settings')
    const shell = new Settings({ within: page })
    // the list of sections is the first screen
    await shell.styleOf('sidebar', 'display').should.not.equal('none')
    await shell.styleOf('main', 'display').should.equal('none')
    // at the full width
    await the((await shell.boxOf('sidebar')).width).should.equal(375)
    // a touch target
    await the((await shell.boxOf(shell.links[0]!)).height >= 44).should.be.true()

    await shell.pick('Billing')
    await shell.styleOf('sidebar', 'display').should.equal('none')
    await shell.styleOf('main', 'display').should.not.equal('none')
    await shell.page.read('title').should.equal('Billing')
    const back = new ButtonHarness({ name: 'back', within: shell.page })
    // the back button is in the page's nav
    await the(shell.page.nav.contains(back.element)).should.be.true()
    await back.click()
    // back to the list
    await shell.styleOf('sidebar', 'display').should.not.equal('none')
    await shell.styleOf('main', 'display').should.equal('none')
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the sub-navigation is on the right of the page', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebSettings /></DirectionProvider>
      </template>,
    )
    const shell = new Settings()
    await the(
      (await shell.boxOf('sidebar')).left >= (await shell.boxOf('main')).right - 1,
    ).should.be.true()
    await a11yAudit()
  })

  test('glass: the header and the sub-navigation are materials', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebSettings /></div>
      </template>,
    )
    const shell = new Settings()
    for (const bar of ['header', 'sidebar'] as const) {
      await shell.styleOf(bar, 'backdrop-filter', '::before').should.include('blur')
    }
    shell.removeGlass()
    // opaque
    await shell.styleOf('header', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | web-settings | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('the page has no controls or actions for the rail, and the rail does no harm', async function () {
    await render(<template><WebSettings /></template>)
    const app = new Settings()
    const main = new Region(() => app.main)
    await app.read('hasShellToolbar').should.be.true()
    await app.shellToolbar.read('controls').should.eql([])
    await app.shellToolbar.read('items').should.eql([])
    // Save stays on the page
    await main.read('buttons').should.include('Save changes')
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.read('hasShellToolbar').should.be.false()
    await main.read('buttons').should.include('Save changes')
  })
})
