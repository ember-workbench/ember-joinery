import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { EmptyHarness, the, POSTURE_INPUTS, setupDevicePosture } from '@ember-joinery/test-support'
import WebStacked from 'docs-app/examples/web-stacked'
import { Example } from 'docs-app/components/example'
import { Frame, Shell } from 'docs-app/tests/helpers/harnesses/examples/web-stacked'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

/** Renders the example in its 375px frame, and gives the body of the frame's document. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  return new Frame().showPhone()
}

module('Example | web-stacked', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a sticky header with the navigation, a page, and a footer', async function () {
    await render(<template><WebStacked /></template>)
    const app = new Shell()
    // no sidebar
    await app.read('has', 'sidebar').should.be.false()
    // the page scrolls
    await app.read('isFullscreen').should.be.false()
    await app.styleOf('header', 'position').should.equal('sticky')
    await app.textOf('header').should.include('Fernway')
    await app.read('navTexts').should.eql(['Home', 'Projects', 'Team', 'Billing'])
    await app.attributeOf(app.link('Home'), 'aria-current').should.equal('page')
    await app.read('count', 'main').should.equal(1)
    await app.read('count', 'h1').should.equal(1)

    await app.page.read('title').should.equal('Home')
    // a grid of cards
    await app.read('cards').should.have.length(9)
    // max-w-6xl
    await app.page.styleOf('element', 'max-width').should.equal('1152px')
    // the footer does not stick
    await app.styleOf('footer', 'position').should.equal('static')
    await app.classesOf('footer').should.not.include('jn-material')

    await app.follow('Team')
    await app.page.read('title').should.equal('Team')
    await app.attributeOf(app.link('Team'), 'aria-current').should.equal('page')
    await app.attributeOf(app.link('Home'), 'aria-current').should.be.null()
    await app.page.find(EmptyHarness).read('title').should.equal('No teammates yet')

    await app.user.open()
    await app.user.read('items').should.eql(['Profile', 'Settings', 'Log out'])
    await app.user.close()
    await a11yAudit()
  })

  test('on a phone: a menu button opens a sheet with the same links', async function () {
    const page = await phoneFrame('web-stacked')
    const app = new Shell({ within: page })
    // no link row
    await app.styleOf('nav', 'display').should.equal('none')
    await app.menu.attributeOf('trigger', 'aria-label').should.equal('Open menu')
    const trigger = await app.menu.boxOf('trigger')
    // a touch target of 44px
    await the(trigger.height >= 44).should.be.true()
    await app.menu.read('isOpen').should.be.false()

    await app.menu.open()
    await app.menu.read('isOpen').should.be.true()
    await app.read('menuTexts').should.eql(['Home', 'Projects', 'Team', 'Billing'])
    await app.follow('Projects', app.menu.content!)
    await waitUntil(() => !app.menu.isOpen)
    // a link closes the sheet and shows its screen
    await app.page.read('title').should.equal('Projects')

    await app.menu.open()
    await app.menu.close()
    await app.menu.read('isOpen').should.be.false()
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the navigation starts at the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebStacked /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const nav = await app.boxOf('nav')
    const user = await app.user.boxOf('trigger')
    // the navigation is on the right of the user menu
    await the(nav.left >= user.right).should.be.true()
    const home = await app.boxOf(app.link('Home'))
    const billing = await app.boxOf(app.link('Billing'))
    // and its first link is the rightmost
    await the(home.left >= billing.right).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebStacked /></div>
      </template>,
    )
    // the header blurs what scrolls under it
    await new Shell().styleOf('header', 'backdrop-filter', '::before').should.include('blur')
    await a11yAudit()

    await render(<template><WebStacked /></template>)
    // no glass without the attribute
    await new Shell().styleOf('header', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | web-stacked | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('the menu button and New project go to the rail, and come back without it', async function () {
    await render(<template><WebStacked /></template>)
    const app = new Shell()
    const header = new Region(() => app.header)
    const main = new Region(() => app.main)
    await app.read('hasShellToolbar').should.be.true()
    await app.shellToolbar.read('controlNames').should.eql(['Open menu'])
    await app.shellToolbar.read('itemNames').should.eql(['New project'])
    await header.read('buttons').should.not.include('Open menu')
    await main.read('buttons').should.not.include('New project')
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.read('hasShellToolbar').should.be.false()
    await header.read('buttons').should.include('Open menu')
    await main.read('buttons').should.include('New project')
  })
})
