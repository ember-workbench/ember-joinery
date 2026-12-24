import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { focus, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Toaster } from '@ember-joinery/ember'
import {
  CardHarness,
  DropdownMenuHarness,
  InputHarness,
  SelectHarness,
  SidebarHarness,
  ToasterHarness,
  ToggleGroupHarness,
  pressKey,
  sendPointer,
  setupToaster,
  the,
} from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import Dashboard01 from 'docs-app/examples/dashboard-01'
import { Example } from 'docs-app/components/example'
import {
  DashboardSidebar,
  Sections,
  phonePage,
} from 'docs-app/tests/helpers/harnesses/examples/dashboard-01'

/**
 * Two of upstream's colours fall short of the 4.5:1 WCAG AA asks of small text: the avatar's
 * initials, `--muted-foreground` on `--muted` (the Avatar page's Accessibility notes say how an
 * app can darken it), and a selected row's muted text (its type badge, and an unassigned
 * reviewer's placeholder), `--muted-foreground` on the row's `--muted` tint. So the audit runs
 * every rule but colour contrast over the whole example, then colour contrast over all of it
 * but those.
 */
const ALL_BUT_CONTRAST = { rules: { 'color-contrast': { enabled: false } } }

const BUT_UPSTREAM_COLOURS = {
  include: [['#ember-testing-container']],
  exclude: [
    ['[data-slot="avatar-fallback"]'],
    ['tr[data-state="selected"] .text-muted-foreground'],
    ['tr[data-state="selected"] [data-slot="select-value"]'],
  ],
  runOnly: ['color-contrast'],
}

module('Example | dashboard-01', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('a dashboard: an inset sidebar, four section cards, a chart and a table', async function () {
    await render(<template><Dashboard01 /></template>)
    const sidebar = new DashboardSidebar()
    await sidebar.read('variant').should.equal('inset')
    await sidebar.read('state').should.equal('expanded')
    await sidebar
      .read('menuButtonLabels')
      .should.eql([
        'Acme Inc.',
        'Quick Create',
        'Dashboard',
        'Lifecycle',
        'Analytics',
        'Projects',
        'Team',
        'Data Library',
        'Reports',
        'Word Assistant',
        'More',
        'Settings',
        'Get Help',
        'Search',
        'CN shadcn m@example.com',
      ])
    await sidebar.read('groupLabels').should.eql(['Documents'])
    // --sidebar-width: calc(var(--spacing) * 72)
    await sidebar.styleOf('container', 'width').should.equal('288px')
    await sidebar.textOf('pageTitle').should.equal('Documents')
    // --header-height
    await sidebar.styleOf('pageHeader', 'height').should.equal('48px')

    const cards = CardHarness.findAll().slice(0, 4)
    const expected: [string, string, string][] = [
      ['Total Revenue', '$1,250.00', '+12.5%'],
      ['New Customers', '1,234', '-20%'],
      ['Active Accounts', '45,678', '+12.5%'],
      ['Growth Rate', '4.5%', '+4.5%'],
    ]
    await the(cards).should.have.length(4)
    for (const [index, card] of cards.entries()) {
      const [description, title, change] = expected[index]!
      await card.read('description').should.equal(description)
      await card.read('title').should.equal(title)
      await card.textOf('action').should.equal(change)
    }

    const chart = new ChartHarness()
    // the last 3 months, stacked
    await the(chart.series.map(series => [series.key, series.points.length])).should.eql([
      ['mobile', 91],
      ['desktop', 91],
    ])

    const table = new Sections()
    await table.read('rowCount').should.equal(10)
    await the(table.headers.slice(0, 3)).should.eql([
      'Cover page',
      'Table of contents',
      'Executive summary',
    ])
    await table.read('pageText').should.equal('Page 1 of 7')
    await table.views
      .read('tabValues')
      .should.eql(['outline', 'past-performance', 'key-personnel', 'focus-documents'])
    await table.views.read('selected').should.equal('outline')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_UPSTREAM_COLOURS)

    await sidebar.toggle()
    await sidebar.read('state').should.equal('collapsed')
    // it slides off the page
    await sidebar.read('collapsible').should.equal('offcanvas')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_UPSTREAM_COLOURS)
  })

  test("the chart's range: the last 3 months, 30 days or 7 days", async function () {
    await render(<template><Dashboard01 /></template>)
    const range = new ToggleGroupHarness()
    await range.read('value').should.eql(['90d'])
    await range.read('variant').should.equal('outline')
    const chart = new ChartHarness()

    await range.toggle('30d')
    await range.read('value').should.eql(['30d'])
    // June, and the last day of May
    await the(chart.series[0]!.points).should.have.length(31)
    await range.toggle('7d')
    // June 23 to 30
    await the(chart.series[0]!.points).should.have.length(8)

    await chart.hover(0)
    // Upstream's labels read each date in the browser's time zone, as these do.
    const first = new Date('2024-06-23').toLocaleDateString('en-US', {
      month: 'short',
      day: 'numeric',
    })
    await the(chart.tooltip?.label).should.equal(first)
    await the(chart.tooltip?.indicator).should.equal('dot')
    // the top of the stack first
    await the(chart.tooltip?.names).should.eql(['Desktop', 'Mobile'])
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_UPSTREAM_COLOURS)

    await chart.unhover()
    await range.toggle('90d')
    // back to the last 3 months
    await the(chart.series[0]!.points).should.have.length(91)
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_UPSTREAM_COLOURS)
  })

  test('rows are selected, paged, and their columns shown or hidden', async function () {
    await render(<template><Dashboard01 /></template>)
    const table = new Sections()
    await table.read('selectionText').should.equal('0 of 68 row(s) selected.')
    await table.toggleRow(1)
    await table.read('isSelected', 1).should.be.true()
    await the(table.selectAll?.state).should.equal('indeterminate')
    await table.toggleAll()
    await table.read('selectionText').should.equal('10 of 68 row(s) selected.')

    await table.nextPage()
    await table.read('pageText').should.equal('Page 2 of 7')
    // the next page starts unselected
    await table.read('isSelected', 0).should.be.false()

    await table.rowsPerPage.open()
    await table.rowsPerPage.select('20')
    await table.read('rowCount').should.equal(20)
    // the page that holds the first row shown
    await table.read('pageText').should.equal('Page 1 of 4')

    await table.columnOptions().should.eql(['type', 'status', 'target', 'limit', 'reviewer'])
    await table.viewOptions.select('status')
    await table.read('isColumnShown', 'status').should.be.false()
    await table.read('isColumnShown', 'type').should.be.true()
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_UPSTREAM_COLOURS)
  })

  test('the keyboard drags a row to a new place, and says so', async function () {
    await render(<template><Dashboard01 /></template>)
    const table = new Sections()
    const handle = table.handle(0)
    await table.attributeOf(handle, 'aria-roledescription').should.equal('sortable')
    await table.textOf(table.instructionsFor(handle)).should.match(/^To pick up a draggable item/)

    await focus(handle)
    await pressKey(' ')
    await table.attributeOf(handle, 'aria-pressed').should.equal('true')
    await table.attributeOf(table.row(0), 'data-dragging').should.equal('true')
    await table.read('announcement').should.equal('Picked up draggable item 1.')

    await pressKey('ArrowDown')
    await pressKey('ArrowDown')
    await table
      .read('announcement')
      .should.equal('Draggable item 1 was moved over droppable area 3.')
    // the row moves down
    await table.read('transformOf', 0).should.not.equal('')

    await pressKey(' ')
    await the(table.headers.slice(0, 3)).should.eql([
      'Table of contents',
      'Executive summary',
      'Cover page',
    ])
    await table
      .read('announcement')
      .should.equal('Draggable item 1 was dropped over droppable area 3')
    await table.attributeOf(table.handle(2), 'aria-pressed').should.be.null()
    // the moved row keeps focus
    await table.isFocusedAt(table.handle(2)).should.be.true()
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_UPSTREAM_COLOURS)

    await pressKey(' ')
    await pressKey('ArrowUp')
    await pressKey('Escape')
    await table
      .read('announcement')
      .should.equal('Dragging was cancelled. Draggable item 1 was dropped.')
    // Escape puts it back
    await the(table.headers[2]).should.equal('Cover page')

    // dnd-kit's sortable keyboard coordinates find no row beside one in a column.
    await pressKey(' ')
    const right = await pressKey('ArrowRight')
    await pressKey('ArrowLeft')
    // the page does not scroll
    await the(right).should.be.true()
    // nor does the row move
    await table.read('announcement').should.equal('Picked up draggable item 1.')
    await table.read('transformOf', 2).should.equal('')
    await pressKey(' ')
    // it drops where it was
    await the(table.headers[2]).should.equal('Cover page')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_UPSTREAM_COLOURS)
  })

  test('a pointer drags a row by its handle', async function () {
    await render(<template><Dashboard01 /></template>)
    const table = new Sections()
    const handle = table.handle(0)
    const row = await table.boxOf(table.row(0))
    const x = (await table.boxOf(handle)).left + 2
    const y = row.top + row.height / 2

    await sendPointer(handle, 'pointerdown', { clientX: x, clientY: y })
    await table.read('announcement').should.equal('Picked up draggable item 1.')
    await sendPointer(handle, 'pointermove', { clientX: x, clientY: y + row.height * 1.6 })
    await table
      .read('announcement')
      .should.equal('Draggable item 1 was moved over droppable area 3.')
    await sendPointer(handle, 'pointerup', { clientX: x, clientY: y + row.height * 1.6 })
    await the(table.headers.slice(0, 3)).should.eql([
      'Table of contents',
      'Executive summary',
      'Cover page',
    ])
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_UPSTREAM_COLOURS)
  })

  test('a finger drags a row by its handle, as upstream’s touch sensor does', async function () {
    await render(<template><Dashboard01 /></template>)
    const table = new Sections()
    const handle = table.handle(1)
    // a touch on the handle drags the row; it doesn’t scroll the page, which would cancel it
    await table.styleOf(handle, 'touch-action').should.equal('none')
    const row = await table.boxOf(table.row(1))
    const x = (await table.boxOf(handle)).left + 2
    const y = row.top + row.height / 2
    const touch = { pointerType: 'touch', pointerId: 7 }

    await sendPointer(handle, 'pointerdown', { ...touch, clientX: x, clientY: y })
    await table.read('announcement').should.equal('Picked up draggable item 2.')
    await sendPointer(handle, 'pointermove', { ...touch, clientX: x, clientY: y - row.height })
    await table
      .read('announcement')
      .should.equal('Draggable item 2 was moved over droppable area 1.')
    await sendPointer(handle, 'pointerup', { ...touch, clientX: x, clientY: y - row.height })
    await the(table.headers.slice(0, 2)).should.eql(['Table of contents', 'Cover page'])

    // A touch the browser takes back (a pan it began before the handle) ends in pointercancel,
    // which puts the row back.
    await sendPointer(table.handle(1), 'pointerdown', { ...touch, clientX: x, clientY: y })
    await sendPointer(table.handle(1), 'pointercancel', { ...touch, clientX: x, clientY: y })
    await table
      .read('announcement')
      .should.equal('Dragging was cancelled. Draggable item 1 was dropped.')
    await the(table.headers.slice(0, 2)).should.eql(['Table of contents', 'Cover page'])
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_UPSTREAM_COLOURS)
  })

  test('the views: the tabs switch what the table shows, and the View select lists them', async function () {
    await render(<template><Dashboard01 /></template>)
    const table = new Sections()
    const views = table.views
    await table
      .read('viewTriggerTexts')
      .should.eql(['Outline', 'Past Performance 3', 'Key Personnel 2', 'Focus Documents'])
    await views.read('isShown', 'outline').should.be.true()

    await views.select('past-performance')
    await views.read('selected').should.equal('past-performance')
    // its placeholder
    await views.read('isShown', 'past-performance').should.be.true()
    // and not the table
    await views.read('isShown', 'outline').should.be.false()
    await views.press('ArrowRight')
    // the arrow keys move along the tabs
    await views.read('selected').should.equal('key-personnel')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_UPSTREAM_COLOURS)

    // Below @4xl/main (a narrow page) the select stands in for the tabs. As upstream's, it is a
    // select of its own (`defaultValue="outline"`), not tied to them.
    const select = table.viewSelect
    await select.read('label').should.equal('View')
    await select.read('valueText').should.equal('Outline')
    await select.open()
    await select
      .read('optionTexts')
      .should.eql(['Outline', 'Past Performance', 'Key Personnel', 'Focus Documents'])
    await select.select('focus-documents')
    await select.read('valueText').should.equal('Focus Documents')
    await views.select('outline')
    await views.read('isShown', 'outline').should.be.true()
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_UPSTREAM_COLOURS)
  })

  test('on a phone: the sidebar is a sheet, the chart shows 7 days, and a row opens from below', async function () {
    // The guide's frame at 375px, as its width switcher shows it: the sidebar's provider
    // measures the window it renders in, the frame's.
    await render(
      <template>
        <Example @name="dashboard-01" @title="dashboard-01" @block={{true}} @blockHeight={{1000}} />
      </template>,
    )
    const page = await phonePage()
    const sidebar = new SidebarHarness({ within: page })
    await waitUntil(() => sidebar.isMobile)
    // a sheet, closed
    await sidebar.read('isOpen').should.be.false()
    await sidebar.toggle()
    await sidebar.sheet.read('isOpen').should.be.true()
    await sidebar.read('side').should.equal('left')
    // the same sidebar, in the sheet
    await the(sidebar.menuButtonLabels.includes('Settings')).should.be.true()
    await sidebar.sheet.close()
    await sidebar.read('isOpen').should.be.false()

    // Upstream's effect: on a phone, the chart's range becomes the last 7 days.
    const range = new SelectHarness({ within: new CardHarness({ within: page, index: 4 }) })
    const chart = new ChartHarness({ within: page })
    await waitUntil(() => range.valueText === 'Last 7 days')
    await the(chart.series[0]!.points).should.have.length(8)
    await range.open()
    await range.select('30d')
    // a range picked after that stands
    await range.read('valueText').should.equal('Last 30 days')
    await the(chart.series[0]!.points).should.have.length(31)

    const table = new Sections({ within: page })
    // the View select, not the tabs
    await table.viewSelect.read('valueText').should.equal('Outline')
    const drawer = table.viewer(0)
    await drawer.open()
    await drawer.afterOpening()
    // from the bottom of the screen
    await drawer.read('direction').should.equal('bottom')
    await drawer.textOf('title').should.equal('Cover page')
    // without its chart
    await drawer.read('findAll', ChartHarness).should.have.length(0)
    await drawer.close()
    await drawer.read('isOpen').should.be.false()
    // axe doesn't enter the frame; the frame around it is audited here, the block above.
    await a11yAudit()
  })

  test("a row's header opens its drawer, and its target saves with a toast", async function () {
    await render(
      <template>
        <Dashboard01 />
        <Toaster />
      </template>,
    )
    const table = new Sections()
    const drawer = table.viewer(0)
    await drawer.open()
    await drawer.afterOpening()
    await drawer.read('isOpen').should.be.true()
    // beside the page, on a wide screen
    await drawer.read('direction').should.equal('right')
    await drawer.textOf('title').should.equal('Cover page')
    const fields = drawer.findAll(InputHarness)
    await the(fields.map(field => [field.label, field.value])).should.eql([
      ['Header', 'Cover page'],
      ['Target', '18'],
      ['Limit', '5'],
    ])
    // its chart
    await the(Boolean(drawer.find(ChartHarness).series.length)).should.be.true()
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_UPSTREAM_COLOURS)
    await drawer.close()
    await drawer.read('isOpen').should.be.false()

    const target = new InputHarness({ within: table.cell(0, 'target') })
    await target.read('label').should.equal('Target')
    await target.fillIn('20')
    // Enter in the input submits its form; a test's keydown can't, so this submits it as Enter does.
    target.control.form!.requestSubmit()
    const toaster = new ToasterHarness()
    const toast = await toaster.waitForToast('Saving Cover page')
    await toast.read('isLoading').should.be.true()
    await toaster.waitForToast('Done')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_UPSTREAM_COLOURS)
  })

  test("a row's actions, and the reviewer it has yet to be assigned", async function () {
    await render(<template><Dashboard01 /></template>)
    const table = new Sections()
    const actions = new DropdownMenuHarness({ within: table.cell(0, 'actions') })
    await actions.open()
    await actions.read('items').should.eql(['Edit', 'Make a copy', 'Favorite', 'Delete'])
    await actions.close()

    const unassigned = table.column('reviewer').indexOf('Reviewer Assign reviewer')
    // the eighth section has none yet
    await the(unassigned).should.equal(7)
    const reviewer = new SelectHarness({ within: table.cell(unassigned, 'reviewer') })
    await reviewer.read('label').should.equal('Reviewer')
    await reviewer.read('isPlaceholder').should.be.true()
    await reviewer.open()
    await reviewer.read('optionTexts').should.eql(['Eddie Lake', 'Jamik Tashpulatov'])
    await reviewer.select('Eddie Lake')
    await reviewer.read('valueText').should.equal('Eddie Lake')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_UPSTREAM_COLOURS)
  })
})
