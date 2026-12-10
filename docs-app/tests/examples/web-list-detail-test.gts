import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, getRootElement, render, settled, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  DocumentHarness,
  EmptyHarness,
  InputHarness,
  PageHarness,
  SidebarHarness,
  SplitViewHarness,
  child,
  POSTURE_INPUTS,
  setupDevicePosture,
  the,
} from '@ember-joinery/test-support'
import WebListDetail from 'docs-app/examples/web-list-detail'
import { Example } from 'docs-app/components/example'

/** The guide's example: its width switcher, and the frame that shows the example at 375px. */
class ExampleFrame extends DocumentHarness {
  get phoneWidth(): HTMLElement | null {
    return getRootElement().querySelector('[data-test-example-width="375"]')
  }

  get phone(): HTMLIFrameElement | null {
    return getRootElement().querySelector('iframe[width="375"]')
  }

  /** Switches to 375px, and gives the frame's body once `selector` is in it. */
  async phoneBody(selector: string): Promise<HTMLElement> {
    await click(this.phoneWidth!)
    await waitUntil(() => this.phone?.contentDocument?.querySelector(selector))
    return this.phone!.contentDocument!.body
  }
}

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  return new ExampleFrame().phoneBody('[data-jn-split-view]')
}

/** The shell, as a page object: the sidebar's provider is its root, and the frame is in it. */
class Shell extends SidebarHarness {
  @child(AppShellHarness) declare frame: AppShellHarness
  @child(SplitViewHarness, 'contacts') declare split: SplitViewHarness
  @child(PageHarness) declare page: PageHarness
  @child(InputHarness, 'search') declare search: InputHarness

  /** The title of the screen: the shell's one `<h1>`. */
  get title(): string {
    return this.frame.header.querySelector('h1')!.textContent!.trim()
  }

  /** The links of the list column, one for each contact. */
  get rows(): HTMLElement[] {
    return [...this.split.sidebar.querySelectorAll<HTMLElement>('ul a')]
  }

  /** The name of each contact in the list. */
  get rowNames(): string[] {
    return this.rows.map(row => row.querySelector('[data-name]')!.textContent!.trim())
  }

  row(contact: string): HTMLElement {
    return this.rows[this.rowNames.indexOf(contact)]!
  }

  /** The height of the split view's back button now, or 0 without one. */
  get backButtonHeight(): number {
    return this.split.backButton?.getBoundingClientRect().height ?? 0
  }

  /** The number of `<main>` landmarks in the shell. */
  get mainCount(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `<h1>` headings in the shell. */
  get h1Count(): number {
    return this.element.querySelectorAll('h1').length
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

module('Example | web-list-detail', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a sidebar, a list of contacts and the detail of one', async function () {
    await render(<template><WebListDetail /></template>)
    const app = new Shell()
    await app.frame.read('layout').should.equal('alt')
    await app.frame.read('isFullscreen').should.be.true()
    // the Sidebar is in the sidebar region
    await the(app.frame.sidebar.contains(app.container)).should.be.true()
    // the trigger is in the header
    await the(app.frame.header.contains(app.trigger)).should.be.true()
    await app.read('mainCount').should.equal(1)
    await app.read('h1Count').should.equal(1)
    await app.read('title').should.equal('Contacts')

    await app.read('menuButtonLabels').should.eql(['Contacts', 'Companies', 'Deals', 'Tasks'])
    await app.menuButton('Contacts').read('isActive').should.be.true()
    await app.menuButton('Contacts').attributeOf('element', 'aria-current').should.equal('page')

    await app.split.read('isCompact').should.be.false()
    await app.split.read('columnNames').should.eql(['sidebar', 'detail'])
    await app.read('rows').should.have.length(16)
    await app.attributeOf(app.row('Adele Fontaine'), 'aria-current').should.equal('page')
    // the first contact, to start
    await app.page.read('title').should.equal('Adele Fontaine')

    await click(app.row('Dmitri Volkov'))
    // the detail follows the list
    await app.page.read('title').should.equal('Dmitri Volkov')
    await app.page.read('description').should.equal('IT Director, Baltic Freight')
    await app.attributeOf(app.row('Dmitri Volkov'), 'aria-current').should.equal('page')
    await app.attributeOf(app.row('Adele Fontaine'), 'aria-current').should.be.null()

    await app.search.fillIn('baltic')
    // the search filters
    await app.read('rowNames').should.eql(['Dmitri Volkov', 'Katya Sorokina'])
    await app.search.clear()

    const before = app.split.widthOf('sidebar')
    await app.split.pressSeparator(0, 'ArrowRight')
    // the arrow keys move the divider
    await the(app.split.widthOf('sidebar') > before).should.be.true()

    await app.split.toggleSidebar()
    // the toggle hides the list
    await app.split.read('columnNames').should.eql(['detail'])
    await app.split.toggleSidebar()
    await app.split.read('columnNames').should.eql(['sidebar', 'detail'])
    await a11yAudit()

    await app.menuButton('Deals').click()
    await app.read('title').should.equal('Deals')
    await app.menuButton('Deals').read('isActive').should.be.true()
    await app.find(EmptyHarness).read('title').should.equal('No Deals yet')
    await a11yAudit()
  })

  test('on a phone: the list, then the detail with a back button, and the sidebar is a sheet', async function () {
    const page = await phoneFrame('web-list-detail')
    const app = new Shell({ within: page })
    await waitUntil(() => app.isMobile && app.split.isCompact)
    // the list is the first screen
    await app.split.read('compactColumn').should.equal('sidebar')
    await app.split.read('backButton').should.be.null()
    // a 44px target
    await the((await app.boxOf(app.row('Carmen Ortega'))).height >= 44).should.be.true()

    await click(app.row('Carmen Ortega'))
    // a row shows the detail
    await app.split.read('compactColumn').should.equal('detail')
    await app.page.read('title').should.equal('Carmen Ortega')
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.backButtonHeight >= 44)
    // a 44px target
    await the((await app.split.boxOf('backButton')).height >= 44).should.be.true()
    await app.split.back()
    // back returns to the list
    await app.split.read('compactColumn').should.equal('sidebar')

    // the app navigation is a sheet, closed
    await app.read('isOpen').should.be.false()
    await app.toggle()
    await app.sheet.read('isOpen').should.be.true()
    await app.menuButton('Tasks').click()
    await waitUntil(() => !app.isOpen)
    // a link closes the sheet and shows its screen
    await app.read('title').should.equal('Tasks')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the sidebar is on the right, and the list is on the right of the detail', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebListDetail /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    await waitUntil(() => app.side === 'right')
    const nav = await app.boxOf('container')
    const list = await app.split.boxOf('sidebar')
    const detail = await app.split.boxOf('detail')
    // the sidebar starts where the list ends
    await the(nav.left >= list.right - 1).should.be.true()
    // the list starts where the detail ends
    await the(list.left >= detail.right - 1).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebListDetail /></div>
      </template>,
    )
    // the header is glass
    await new Shell().frame.styleOf('header', 'backdrop-filter', '::before').should.include('blur')
    // the sidebar is a material
    await new Shell().frame.classesOf('sidebar').should.include('jn-material')
    await a11yAudit()

    await render(<template><WebListDetail /></template>)
    // no glass without the attribute
    await new Shell().frame.styleOf('header', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | web-list-detail | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  // Open in landscape, the page is 867px wide: the shell shows its columns, and the strip has the rail.
  const rail = setupDevicePosture(hooks, POSTURE_INPUTS.openLandscape)

  test('the two toggles and Add contact go to the rail, and come back without it', async function (assert) {
    await render(<template><WebListDetail /></template>)
    const app = new Shell()
    assert.true(app.frame.hasShellToolbar)
    assert.deepEqual(railNames(app.frame.shellToolbar.controls), [
      'Toggle Sidebar',
      'Toggle the list',
    ])
    assert.deepEqual(railNames(app.frame.shellToolbar.items), ['Add contact'])
    assert.notOk(buttonNames(app.frame.header).includes('Toggle Sidebar'), 'not in the header')
    assert.notOk(buttonNames(app.frame.header).includes('Add contact'), 'not in the header')
    assert.notOk(buttonNames(app.split.element).includes('Toggle the list'), 'not in the detail')
    await a11yAudit()

    rail.set(undefined)
    await settled()
    assert.false(app.frame.hasShellToolbar)
    assert.ok(buttonNames(app.frame.header).includes('Toggle Sidebar'), 'back in the header')
    assert.ok(buttonNames(app.frame.header).includes('Add contact'), 'back in the header')
    assert.ok(buttonNames(app.split.element).includes('Toggle the list'), 'back in the detail')
  })
})
