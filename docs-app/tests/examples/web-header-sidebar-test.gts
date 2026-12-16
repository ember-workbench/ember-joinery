import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  EmptyHarness,
  TableHarness,
  the,
  POSTURE_INPUTS,
  setupDevicePosture,
} from '@ember-joinery/test-support'
import WebHeaderSidebar from 'docs-app/examples/web-header-sidebar'
import { phoneFrame, Shell } from 'docs-app/tests/helpers/harnesses/examples/web-header-sidebar'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

module('Example | web-header-sidebar', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: the header over the sidebar, the content and an aside', async function () {
    await render(<template><WebHeaderSidebar /></template>)
    const app = new Shell()
    await app.frame.read('layout').should.equal('default')
    // the trigger is in the header
    await the(app.frame.header.contains(app.trigger)).should.be.true()
    await app.frame.textOf('header').should.include('Ledgerline')
    await app.search.read('label').should.equal('Search')
    // the user menu is in the header
    await the(app.frame.header.contains(app.user.trigger)).should.be.true()
    // the sidebar starts below the header
    await app.styleOf('container', 'top').should.equal(await app.frame.styleOf('header', 'height'))
    await app.read('mainCount').should.equal(1)
    await app.read('h1Count').should.equal(1)

    await app.read('groupLabels').should.eql(['Billing', 'Workspace'])
    await app
      .read('menuButtonLabels')
      .should.eql(['Invoices', 'Customers', 'Payouts', 'Team', 'Settings'])
    await app.menuButton('Invoices').read('isActive').should.be.true()
    await app.menuButton('Invoices').attributeOf('element', 'aria-current').should.equal('page')
    await app.page.read('title').should.equal('Invoices')
    await app.page.find(TableHarness).read('rowCount').should.equal(16)

    await the(app.frame.has('aside')).should.be.true()
    await app.frame.attributeOf('aside', 'aria-label').should.equal('Invoice details')
    // the first invoice, to start
    await app.frame.textOf('aside').should.include('INV-2041')
    await app.invoice('INV-2038').click()
    // the aside follows the selection
    await app.frame.textOf('aside').should.include('INV-2038')
    await app.invoice('INV-2038').attributeOf('element', 'aria-pressed').should.equal('true')

    await app.search.fillIn('quill')
    // the search filters the invoices
    await app.page.find(TableHarness).read('rowCount').should.equal(2)
    await app.search.clear()

    await app.user.open()
    await app.user.read('items').should.eql(['Profile', 'Billing', 'Log out'])
    await app.user.close()

    await app.menuButton('Customers').click()
    await app.page.read('title').should.equal('Customers')
    await app.page.find(EmptyHarness).read('title').should.equal('No customers yet')
    // the aside is the invoices screen only
    await the(app.frame.has('aside')).should.be.false()

    await app.toggle()
    await app.read('state').should.equal('collapsed')
    // it slides off the screen
    await app.read('collapsible').should.equal('offcanvas')
    await a11yAudit()
  })

  test('on a phone: the sidebar is a sheet, and a button stands in for the search field', async function () {
    const page = await phoneFrame('web-header-sidebar')
    const app = new Shell({ within: page })
    await waitUntil(() => app.isMobile)
    // a sheet, closed
    await app.read('isOpen').should.be.false()
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.triggerHeight >= 44)
    // a touch target of 44px
    await the((await app.boxOf('trigger')).height >= 44).should.be.true()

    await app.toggle()
    await app.sheet.read('isOpen').should.be.true()
    await app.menuButton('Payouts').click()
    await waitUntil(() => !app.isOpen)
    // a link closes the sheet and shows its screen
    await app.page.read('title').should.equal('Payouts')
    await app.toggle()
    await app.sheet.close()
    await app.read('isOpen').should.be.false()

    await app.search.styleOf('element', 'display').should.equal('none')
    const button = app.searchToggle
    // the button is in the header
    await the(app.frame.header.contains(button.element)).should.be.true()
    await button.attributeOf('element', 'aria-expanded').should.equal('false')
    await button.click()
    await app.search.styleOf('element', 'display').should.not.equal('none')
    await button.attributeOf('element', 'aria-expanded').should.equal('true')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the sidebar is on the right of the content', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebHeaderSidebar /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    await waitUntil(() => app.side === 'right')
    const nav = await app.boxOf('container')
    const content = await app.page.boxOf()
    // the sidebar starts where the content ends
    await the(nav.left >= content.right - 1).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebHeaderSidebar /></div>
      </template>,
    )
    // the header blurs what scrolls under it
    await new Shell().frame.styleOf('header', 'backdrop-filter', '::before').should.include('blur')
    // the sidebar is a material
    await new Shell().frame.classesOf('sidebar').should.include('jn-material')
    // the aside is a material
    await new Shell().frame.classesOf('aside').should.include('jn-material')
    await a11yAudit()

    await render(<template><WebHeaderSidebar /></template>)
    // no glass without the attribute
    await new Shell().frame.styleOf('header', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | web-header-sidebar | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('the sidebar trigger and New invoice go to the rail, and come back without it', async function () {
    await render(<template><WebHeaderSidebar /></template>)
    const app = new Shell()
    const header = new Region(() => app.frame.header)
    const pageHeader = new Region(() => app.page.header)
    await app.frame.read('hasShellToolbar').should.be.true()
    await app.frame.shellToolbar.read('controlNames').should.eql(['Toggle Sidebar'])
    await app.frame.shellToolbar.read('itemNames').should.eql(['New invoice'])
    await header.read('buttons').should.not.include('Toggle Sidebar')
    await pageHeader.read('buttons').should.eql([])
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.frame.read('hasShellToolbar').should.be.false()
    await header.read('buttons').should.include('Toggle Sidebar')
    await pageHeader.read('buttons').should.eql(['New invoice'])
  })
})
