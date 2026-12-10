import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, getRootElement, render, settled, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  BreadcrumbHarness,
  ButtonHarness,
  CardHarness,
  CommandDialogHarness,
  DropdownMenuHarness,
  EmptyHarness,
  Harness,
  PageHarness,
  SidebarHarness,
  TableHarness,
  child,
  POSTURE_INPUTS,
  setupDevicePosture,
  the,
} from '@ember-joinery/test-support'
import WebSidebar from 'docs-app/examples/web-sidebar'
import { Example } from 'docs-app/components/example'

/** The guide's example block: its width switcher, and the frame that it renders in. */
class ExampleBlock extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The body of the frame at `width` once it shows `ready`, or `null` until then. */
  frameBody(width: number, ready: string): HTMLElement | null {
    const frame = this.element.querySelector<HTMLIFrameElement>(`iframe[width="${width}"]`)
    const body = frame?.contentDocument?.body
    return body?.querySelector(ready) ? body : null
  }

  /** Shows the example at `width`, and gives the body of its frame once it shows `ready`. */
  async showAt(width: number, ready: string): Promise<HTMLElement> {
    await click(this.element.querySelector(`[data-test-example-width="${width}"]`)!)
    await waitUntil(() => this.frameBody(width, ready))
    return this.frameBody(width, ready)!
  }
}

/** Renders the example in its 375px frame, and gives the body of the frame's document. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  return new ExampleBlock().showAt(375, '[data-jn-page-title]')
}

/** The shell, as a page object: the sidebar's provider is its root, and the frame is in it. */
class Shell extends SidebarHarness {
  @child(AppShellHarness) declare frame: AppShellHarness
  @child(PageHarness) declare page: PageHarness
  @child(BreadcrumbHarness) declare breadcrumb: BreadcrumbHarness
  @child(CommandDialogHarness) declare search: CommandDialogHarness

  /** The cards of the page. */
  get cards(): CardHarness[] {
    return this.page.findAll(CardHarness)
  }

  /** The number of `<main>` and of `<h1>` elements in the shell. */
  count(tag: 'main' | 'h1'): number {
    return this.element.querySelectorAll(tag).length
  }

  /** A button of the header, by the start of its accessible name. */
  headerButton(label: string): ButtonHarness {
    const buttons = this.frame.findAll(ButtonHarness)
    return buttons.find(
      button => this.frame.header.contains(button.element) && button.label.startsWith(label),
    )!
  }

  /** The workspace switcher, in the sidebar's header. */
  get workspace(): DropdownMenuHarness {
    return this.findAll(DropdownMenuHarness)[0]!
  }

  /** The user menu, in the sidebar's footer. */
  get user(): DropdownMenuHarness {
    return this.findAll(DropdownMenuHarness)[1]!
  }

  /** Whether the Sidebar is inside the frame's sidebar region. */
  get sidebarInRegion(): boolean {
    return this.frame.sidebar.contains(this.container)
  }

  /** Whether the trigger is inside the frame's header. */
  get triggerInHeader(): boolean {
    return this.frame.header.contains(this.trigger)
  }

  /** Whether the trigger is 44px high or more. */
  get isTriggerTall(): boolean {
    return this.trigger.getBoundingClientRect().height >= 44
  }
}

/** The accessible name of each element: its `aria-label`, else its text. */
const railNames = (elements: Iterable<Element>) =>
  [...elements].map(
    element =>
      element.getAttribute('aria-label') || (element.textContent ?? '').replace(/\s+/g, ' ').trim(),
  )

/** The names of the buttons in `region`. */
const buttonNames = (region: Element) => railNames(region.querySelectorAll('button'))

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
  const rail = setupDevicePosture(hooks, POSTURE_INPUTS.openLandscape)

  test('the sidebar trigger and the page action go to the rail, and come back without it', async function (assert) {
    await render(<template><WebSidebar /></template>)
    const app = new Shell()
    await app.menuButton('Shipments').click()
    assert.true(app.frame.hasShellToolbar)
    assert.deepEqual(railNames(app.frame.shellToolbar.controls), ['Toggle Sidebar'])
    assert.deepEqual(railNames(app.frame.shellToolbar.items), ['New shipment'])
    assert.notOk(buttonNames(app.frame.header).includes('Toggle Sidebar'), 'not in the header')
    assert.notOk(buttonNames(app.frame.main).includes('New shipment'), 'not in the page')
    await a11yAudit()

    rail.set(undefined)
    await settled()
    assert.false(app.frame.hasShellToolbar)
    assert.ok(buttonNames(app.frame.header).includes('Toggle Sidebar'), 'back in the header')
    assert.ok(buttonNames(app.frame.main).includes('New shipment'), 'back in the page')
  })
})
