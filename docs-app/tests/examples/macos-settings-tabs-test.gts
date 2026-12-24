import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { SwitchHarness, the, POSTURE_INPUTS, setupDevicePosture } from '@ember-joinery/test-support'
import MacosSettingsTabs from 'docs-app/examples/macos-settings-tabs'
import { Shell, phoneFrame } from 'docs-app/tests/helpers/harnesses/examples/macos-settings-tabs'

module('Example | macos-settings-tabs', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a settings window with its tabs in the toolbar', async function () {
    await render(<template><MacosSettingsTabs /></template>)
    const app = new Shell()
    await app.frame.read('variant').should.equal('settings')
    // a window in the page, not the viewport
    await app.frame.read('isFill').should.be.false()
    await app.bar.read('title').should.equal('General')
    await app.bar.read('controls').should.equal('none')
    // the tabs are in the toolbar row
    await the(app.bar.toolbar!.contains(app.list)).should.be.true()
    await app.read('tabValues').should.eql(['general', 'appearance', 'accounts', 'advanced'])
    await app.read('triggerTexts').should.eql(['General', 'Appearance', 'Accounts', 'Advanced'])
    await app.read('selected').should.equal('general')
    // the pane is in the body
    await the(app.frame.body.contains(app.panel)).should.be.true()
    await app.read('mainLandmarks').should.equal(1)
    await app.read('topHeadings').should.equal(1)

    const backdrop = await app.boxOf('backdrop')
    const frame = await app.frame.boxOf()
    // the window is in the centre of its backdrop
    await the(
      Math.abs(frame.left + frame.right - backdrop.left - backdrop.right) < 4,
    ).should.be.true()
    const list = await app.boxOf('list')
    // centred tabs
    await the(Math.abs(list.left + list.right - frame.left - frame.right) < 4).should.be.true()
    const icon = await app.boxOf(app.iconOf('general'))
    const label = await app.boxOf(app.labelOf('general'))
    // the icon is over the label
    await the(icon.bottom <= label.top + 1).should.be.true()

    const startup = new SwitchHarness({ within: app.panel! })
    await startup.read('isChecked').should.be.true()
    await startup.toggle()
    // a row of the form works
    await startup.read('isChecked').should.be.false()

    await app.select('appearance')
    // the title follows the pane
    await app.bar.read('title').should.equal('Appearance')
    await app.textOf('panel').should.include('Accent colour')
    await app.press('ArrowRight')
    // the arrow keys move between the panes
    await app.read('selected').should.equal('accounts')
    await app.bar.read('title').should.equal('Accounts')
    await a11yAudit()
  })

  test('on a phone: the window fills the screen', async function () {
    const body = await phoneFrame('macos-settings-tabs')
    const app = new Shell({ within: body })
    await waitUntil(() => app.fillsWidth)
    // as wide as the screen
    await app.read('fillsWidth').should.be.true()
    // and as tall
    await app.read('fillsHeight').should.be.true()
    // a touch target of 44px
    await the((await app.boxOf(app.trigger('advanced'))).height >= 44).should.be.true()

    await app.select('advanced')
    await app.bar.read('title').should.equal('Advanced')
    await app.textOf('panel').should.include('Proxy')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the first tab is on the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><MacosSettingsTabs /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const first = await app.boxOf(app.trigger('general'))
    const last = await app.boxOf(app.trigger('advanced'))
    // the tabs run from the right
    await the(first.left >= last.right - 1).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><MacosSettingsTabs /></div>
      </template>,
    )
    // the title bar is glass
    await new Shell().bar.styleOf('element', 'backdrop-filter', '::before').should.include('blur')
    await a11yAudit()

    await render(<template><MacosSettingsTabs /></template>)
    // no glass without the attribute
    await new Shell().bar.styleOf('element', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | macos-settings-tabs | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('the window does not fill the screen, so it has no rail', async function () {
    await render(<template><MacosSettingsTabs /></template>)
    const app = new Shell()
    await app.frame.read('hasShellToolbar').should.be.false()
    // the tabs stay in the title bar
    await app.read('triggerTexts').should.have.length(4)
    await a11yAudit()
  })
})
