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
import WebSidebar from 'docs-app/examples/web-sidebar'
import { phoneFrame, Shell } from 'docs-app/tests/helpers/harnesses/examples/web-sidebar'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

module('Example | web-sidebar', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a full-height sidebar, a header, and a page that follows the navigation', async function () {
    await render(<template><WebSidebar /></template>)
    const app = new Shell()
    await app.frame.read('layout').should.equal('alt')
    await app.frame.read('isFullscreen').should.be.true()
    // the Sidebar is in the sidebar region
    await app.read('sidebarInRegion').should.be.true()
    // the trigger is in the header
    await app.read('triggerInHeader').should.be.true()
    await app.read('count', 'main').should.equal(1)
    await app.read('count', 'h1').should.equal(1)

    await app.read('groupLabels').should.eql(['Operations', 'Account'])
    await the(app.menuButtonLabels.slice(1, -1)).should.eql([
      'Overview',
      'Shipments',
      'Customers',
      'Reports',
      'Settings',
      'Help',
    ])
    await app.read('menuSubButtonLabels').should.eql(['Delivery times', 'Carrier costs'])
    // it has a rail
    await the(Boolean(app.rail)).should.be.true()
    await app.menuButton('Overview').read('isActive').should.be.true()
    await app.menuButton('Overview').attributeOf('element', 'aria-current').should.equal('page')
    await app.page.read('title').should.equal('Overview')
    await app.breadcrumb.read('current').should.equal('Overview')
    await the(app.cards.map(card => card.description)).should.eql([
      'In transit',
      'Delivered today',
      'Delayed',
      'On-time rate',
    ])

    await app.menuButton('Shipments').click()
    await app.page.read('title').should.equal('Shipments')
    await app.menuButton('Overview').read('isActive').should.be.false()
    await app.menuButton('Shipments').read('isActive').should.be.true()
    const table = app.page.find(TableHarness)
    await table
      .read('columns')
      .should.eql(['Shipment', 'Customer', 'Destination', 'Carrier', 'Status', 'ETA'])
    await table.read('rowCount').should.equal(14)

    await app.menuButton('Customers').click()
    await app.page.find(EmptyHarness).read('title').should.equal('No customers yet')
    await app.menuSubButton('Carrier costs').click()
    await app.page.read('title').should.equal('Carrier costs')
    await app.menuSubButton('Carrier costs').read('isActive').should.be.true()

    await app.toggle()
    await app.read('state').should.equal('collapsed')
    // down to its icons
    await app.read('collapsible').should.equal('icon')
    await a11yAudit()
  })

  test('the menus and the search: a workspace switcher, a user menu, and ⌘K', async function () {
    await render(<template><WebSidebar /></template>)
    const app = new Shell()
    await app.workspace.open()
    await app.workspace
      .read('items')
      .should.eql(['Portside Logistics', 'Coastal Imports', 'Portside Labs'])
    await app.workspace.select('Coastal Imports')
    await the(app.menuButtons[0]!.text.startsWith('Coastal Imports')).should.be.true()

    await app.user.open()
    await app.user.read('items').should.eql(['Account', 'Billing', 'Notifications', 'Log out'])
    await app.user.close()

    await app.search.read('isOpen').should.be.false()
    await app.search.pressHotkey('mod+k')
    await app.search.read('isOpen').should.be.true()
    await app.search.command.read('hasItem', 'Shipments').should.be.true()
    await a11yAudit()
    await app.search.command.choose('Shipments')
    await app.search.read('isOpen').should.be.false()
    await app.page.read('title').should.equal('Shipments')

    await app.headerButton('Search').click()
    // the search button opens it too
    await app.search.read('isOpen').should.be.true()
    await app.search.pressEscape()
    await app.headerButton('Notifications').locate().should.not.be.absent()
    await a11yAudit()
  })

  test('on a phone: the sidebar is a sheet, opened from the header', async function () {
    const app = new Shell({ within: await phoneFrame('web-sidebar') })
    await waitUntil(() => app.isMobile)
    // a sheet, closed
    await app.read('isOpen').should.be.false()
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.isTriggerTall)
    // a touch target of 44px
    await the((await app.boxOf('trigger')).height >= 44).should.be.true()

    await app.toggle()
    await app.sheet.read('isOpen').should.be.true()
    await app.menuButton('Shipments').click()
    await waitUntil(() => !app.isOpen)
    // a link closes the sheet and shows its screen
    await app.page.read('title').should.equal('Shipments')

    await app.toggle()
    await app.sheet.read('isOpen').should.be.true()
    await app.sheet.close()
    await app.read('isOpen').should.be.false()
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the sidebar is on the right of the content', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebSidebar /></DirectionProvider>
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
        <div data-jn-material="glass"><WebSidebar /></div>
      </template>,
    )
    // the header blurs what scrolls under it
    await new Shell().frame.styleOf('header', 'backdrop-filter', '::before').should.include('blur')
    // the sidebar is a material
    await new Shell().frame.classesOf('sidebar').should.include('jn-material')
    await a11yAudit()

    await render(<template><WebSidebar /></template>)
    // no glass without the attribute
    await new Shell().frame.styleOf('header', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | web-sidebar | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  // Open in landscape, the page is 867px wide: the shell shows its columns, and the strip has the rail.
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.openLandscape)

  test('the sidebar trigger and the page action go to the rail, and come back without it', async function () {
    await render(<template><WebSidebar /></template>)
    const app = new Shell()
    const header = new Region(() => app.frame.header)
    const main = new Region(() => app.frame.main)
    await app.menuButton('Shipments').click()
    await app.frame.read('hasShellToolbar').should.be.true()
    await app.frame.shellToolbar.read('controlNames').should.eql(['Toggle Sidebar'])
    await app.frame.shellToolbar.read('itemNames').should.eql(['New shipment'])
    await header.read('buttons').should.not.include('Toggle Sidebar')
    await main.read('buttons').should.not.include('New shipment')
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.frame.read('hasShellToolbar').should.be.false()
    await header.read('buttons').should.include('Toggle Sidebar')
    await main.read('buttons').should.include('New shipment')
  })
})
