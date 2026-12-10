import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  EmptyHarness,
  TableHarness,
  the,
  POSTURE_INPUTS,
  setupDevicePosture,
} from '@ember-joinery/test-support'
import WebMixed from 'docs-app/examples/web-mixed'
import { phoneFrame, Shell } from 'docs-app/tests/helpers/harnesses/examples/web-mixed'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

module('Example | web-mixed', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: the sections in the header, and the pages of a section in the sidebar', async function () {
    await render(<template><WebMixed /></template>)
    const app = new Shell()
    await app.read('layout').should.equal('default')
    await app.read('isFullscreen').should.be.true()
    await app.textOf('header').should.include('Tallybook')
    // the user menu is in the header
    await app.read('userMenuInHeader').should.be.true()
    await app.read('count', 'main').should.equal(1)
    await app.read('count', 'h1').should.equal(1)

    await app.read('sectionNames').should.eql(['Projects', 'Billing', 'Team', 'Settings'])
    await app.attributeOf(app.link(app.sections, 'Projects'), 'aria-current').should.equal('page')
    await app.attributeOf('sidebar', 'aria-label').should.equal('Projects')
    await app.read('pageNames').should.eql(['All projects', 'Archived', 'Templates'])
    await app.attributeOf(app.link(app.pages, 'All projects'), 'aria-current').should.equal('page')
    await app.page.read('title').should.equal('All projects')
    await app.page.find(TableHarness).read('rowCount').should.equal(14)

    await app.locate(app.link(app.sections, 'Billing')).click()
    await app.attributeOf(app.link(app.sections, 'Billing'), 'aria-current').should.equal('page')
    await app.attributeOf(app.link(app.sections, 'Projects'), 'aria-current').should.be.null()
    // the sidebar changes with the section
    await app.read('pageNames').should.eql(['Invoices', 'Payment methods', 'Plans'])
    // a section opens on its first page
    await app.page.read('title').should.equal('Invoices')

    await app.locate(app.link(app.pages, 'Plans')).click()
    await app.page.read('title').should.equal('Plans')
    await app.attributeOf(app.link(app.pages, 'Plans'), 'aria-current').should.equal('page')
    await app.page.find(EmptyHarness).read('title').should.equal('Nothing in Plans yet')

    await app.user.open()
    await app.user.read('items').should.eql(['Profile', 'Notifications', 'Log out'])
    await app.user.close()
    await a11yAudit()
  })

  test('on a phone: a tab bar for the sections, and a stack in each tab', async function () {
    const app = new Shell({ within: await phoneFrame('web-mixed') })
    // no desktop header
    await the(app.has('header')).should.be.false()
    // no sidebar
    await the(app.has('sidebar')).should.be.false()
    // the tab bar is in the footer
    await app.read('tabsInFooter').should.be.true()
    await app.tabs.read('labels').should.eql(['Projects', 'Billing', 'Team', 'Settings'])
    await app.tabs.read('current').should.equal('Projects')
    await app.bar.read('title').should.equal('Projects')
    await app.stack.read('depth').should.equal(0)
    // the first screen has no back button
    await app.stack.read('backButton').should.be.null()

    await app.tabs.select('Billing')
    await app.tabs.read('current').should.equal('Billing')
    await app.bar.read('title').should.equal('Billing')
    await app.read('pageNames').should.eql(['Invoices', 'Payment methods', 'Plans'])
    const row = app.link(app.pages, 'Invoices')
    // a touch target of 44px
    await the((await app.boxOf(row)).height >= 44).should.be.true()

    await app.locate(row).click()
    // a page is on the stack
    await app.stack.read('depth').should.equal(1)
    await app.bar.read('title').should.equal('Invoices')
    await app.stack.read('backLabel').should.equal('Billing')
    await app.page.find(TableHarness).read('rowCount').should.equal(6)
    await app.read('count', 'h1').should.equal(1)

    await app.stack.back()
    await app.stack.read('depth').should.equal(0)
    // back returns to the list of pages
    await app.bar.read('title').should.equal('Billing')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the sidebar is on the right of the content', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebMixed /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const nav = await app.boxOf('sidebar')
    const content = await app.page.boxOf()
    // the sidebar starts where the content ends
    await the(nav.left >= content.right - 1).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebMixed /></div>
      </template>,
    )
    // the header blurs what scrolls under it
    await new Shell().styleOf('header', 'backdrop-filter', '::before').should.match(/blur/)
    // the sidebar is a material
    await new Shell().classesOf('sidebar').should.include('jn-material')
    await a11yAudit()

    await render(<template><WebMixed /></template>)
    // no glass without the attribute
    await new Shell().styleOf('header', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | web-mixed | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('the page action goes to the rail, and comes back without it', async function () {
    await render(<template><WebMixed /></template>)
    const app = new Shell()
    const main = new Region(() => app.main)
    await app.read('hasShellToolbar').should.be.true()
    // no controls: the app has no trigger
    await app.shellToolbar.read('controls').should.eql([])
    await app.shellToolbar.read('itemNames').should.eql(['New project'])
    await main.read('buttons').should.not.include('New project')
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.read('hasShellToolbar').should.be.false()
    await main.read('buttons').should.include('New project')
  })
})
