import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  EmptyHarness,
  TooltipHarness,
  the,
  POSTURE_INPUTS,
  setupDevicePosture,
} from '@ember-joinery/test-support'
import WebRail from 'docs-app/examples/web-rail'
import { phoneFrame, Shell } from 'docs-app/tests/helpers/harnesses/examples/web-rail'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

module('Example | web-rail', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a rail of apps, the views of the app beside it, and the content', async function () {
    await render(<template><WebRail /></template>)
    const app = new Shell()
    // the rail runs the full height
    await app.read('layout').should.equal('alt')
    await app.read('isFullscreen').should.be.true()
    await app.textOf('header').should.include('Northwind Suite')
    await app.read('count', 'main').should.equal(1)
    await app.read('count', 'h1').should.equal(1)

    await app.read('appLabels').should.eql(['Mail', 'Calendar', 'Files', 'Settings'])
    await app.attributeOf(app.link(app.apps, 'Mail'), 'aria-current').should.equal('page')
    // the rail is narrow
    await the((await app.boxOf('rail')).width <= 64).should.be.true()
    await app.attributeOf('viewList', 'aria-label').should.equal('Mail')
    await app.read('viewLabels').should.eql(['Inbox', 'Drafts', 'Sent', 'Archive'])
    await app.attributeOf(app.link(app.views, 'Inbox'), 'aria-current').should.equal('page')
    await app.page.read('title').should.equal('Inbox')
    await app.read('items').should.have.length(14)

    const tip = app.find(TooltipHarness)
    await tip.focus()
    // a tooltip names each icon of the rail
    await tip.read('text').should.equal('Mail')
    await tip.blur()

    await app.locate(app.link(app.apps, 'Files')).click()
    await app.attributeOf(app.link(app.apps, 'Files'), 'aria-current').should.equal('page')
    await app.attributeOf(app.link(app.apps, 'Mail'), 'aria-current').should.be.null()
    // the second tier changes with the app
    await app.read('viewLabels').should.eql(['Recent', 'Shared with me', 'Trash'])
    // an app opens on its first view
    await app.page.read('title').should.equal('Recent')
    await app.textOf('header').should.include('Upload')

    await app.locate(app.link(app.views, 'Trash')).click()
    await app.page.read('title').should.equal('Trash')
    await app.page.find(EmptyHarness).read('title').should.equal('Trash is empty')
    await a11yAudit()
  })

  test('on a phone: the rail is a tab bar, and each tab opens on its views', async function () {
    const app = new Shell({ within: await phoneFrame('web-rail') })
    // no rail
    await the(app.has('sidebar')).should.be.false()
    // no desktop header
    await the(app.has('header')).should.be.false()
    // the tab bar is in the footer
    await app.read('tabBarInFooter').should.be.true()
    await app.tabs.read('labels').should.eql(['Mail', 'Calendar', 'Files', 'Settings'])
    await app.tabs.read('current').should.equal('Mail')
    await app.bar.read('title').should.equal('Mail')
    await app.stack.read('depth').should.equal(0)
    await app.read('viewLabels').should.eql(['Inbox', 'Drafts', 'Sent', 'Archive'])

    await app.tabs.select('Calendar')
    await app.tabs.read('current').should.equal('Calendar')
    await app.bar.read('title').should.equal('Calendar')
    await app.read('viewLabels').should.eql(['Today', 'This week', 'Invitations'])
    const row = app.link(app.views, 'Today')
    // a touch target of 44px
    await the((await app.boxOf(row)).height >= 44).should.be.true()

    await app.locate(row).click()
    // a view is on the stack
    await app.stack.read('depth').should.equal(1)
    await app.bar.read('title').should.equal('Today')
    await app.stack.read('backLabel').should.equal('Calendar')
    await app.read('items').should.have.length(5)
    await app.read('count', 'h1').should.equal(1)

    await app.stack.back()
    await app.stack.read('depth').should.equal(0)
    // back returns to the list of views
    await app.bar.read('title').should.equal('Calendar')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the rail is on the right, then the views, then the content', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebRail /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const rail = await app.boxOf('rail')
    const views = await app.boxOf('viewList')
    const content = await app.page.boxOf()
    // the rail starts where the views end
    await the(rail.left >= views.right - 1).should.be.true()
    // the views start where the content ends
    await the(views.left >= content.right - 2).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebRail /></div>
      </template>,
    )
    // the header blurs what scrolls under it
    await new Shell().styleOf('header', 'backdrop-filter', '::before').should.include('blur')
    // the sidebar is a material
    await new Shell().classesOf('sidebar').should.include('jn-material')
    await a11yAudit()

    await render(<template><WebRail /></template>)
    // no glass without the attribute
    await new Shell().styleOf('header', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | web-rail | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('the header action goes to the rail, and comes back without it', async function () {
    await render(<template><WebRail /></template>)
    const app = new Shell()
    const header = new Region(() => app.header)
    await app.read('hasShellToolbar').should.be.true()
    // no controls: the app has no trigger
    await app.shellToolbar.read('controls').should.eql([])
    await app.shellToolbar.read('itemNames').should.eql(['New message'])
    await header.read('buttons').should.not.include('New message')
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.read('hasShellToolbar').should.be.false()
    await header.read('buttons').should.include('New message')
  })
})
