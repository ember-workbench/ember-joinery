import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender, settled } from '@ember/test-helpers'
import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import type Owner from '@ember/owner'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ArrowUpDown } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import type { CheckedState } from '@ember-joinery/primitives/checkbox'
import { Button, Checkbox, DropdownMenu, Icon, Input, Table } from '@ember-joinery/ember'
import {
  ButtonHarness,
  TableHarness,
  pressKey,
  tab,
  tabOrder,
  the,
} from '@ember-joinery/test-support'
import {
  DataTable,
  FlexRender,
  columnFilteringFeature,
  columnVisibilityFeature,
  createColumnHelper,
  createFilteredRowModel,
  createPaginatedRowModel,
  createSortedRowModel,
  createTable,
  filterFn_includesString,
  flexComponent,
  rowPaginationFeature,
  rowSelectionFeature,
  rowSortingFeature,
  sortFn_alphanumeric,
  sortFn_text,
  tableFeatures,
  constructTable,
  emberReactivity,
  tableState,
  type CellComponentSignature,
  type Column,
  type ColumnFiltersState,
  type EmberTable,
  type HeaderComponentSignature,
  type Row,
  type SortingState,
  type Table as TanStackTable,
  type TableState,
} from '@ember-joinery/data-table'
import { DataTableHarness } from '@ember-joinery/data-table/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

interface Payment {
  id: string
  amount: number
  status: 'pending' | 'processing' | 'success' | 'failed'
  email: string
}

/** Upstream's five payments. */
const FIVE: Payment[] = [
  { id: 'm5gr84i9', amount: 316, status: 'success', email: 'ken99@example.com' },
  { id: '3u1reuv4', amount: 242, status: 'success', email: 'Abe45@example.com' },
  { id: 'derv1ws0', amount: 837, status: 'processing', email: 'Monserrat44@example.com' },
  { id: '5kma53ae', amount: 874, status: 'success', email: 'Silas22@example.com' },
  { id: 'bhqecj4p', amount: 721, status: 'failed', email: 'carmella@example.com' },
]

/** Twelve, for two pages of ten. */
const TWELVE: Payment[] = Array.from({ length: 12 }, (_, index) => ({
  id: `p${index + 1}`,
  amount: (index + 1) * 10,
  status: index % 2 ? 'pending' : 'success',
  email: `user${String(index + 1).padStart(2, '0')}@example.com`,
}))

const features = tableFeatures({
  columnFilteringFeature,
  columnVisibilityFeature,
  rowPaginationFeature,
  rowSelectionFeature,
  rowSortingFeature,
  filteredRowModel: createFilteredRowModel(),
  paginatedRowModel: createPaginatedRowModel(),
  sortedRowModel: createSortedRowModel(),
  filterFns: { includesString: filterFn_includesString },
  sortFns: { alphanumeric: sortFn_alphanumeric, text: sortFn_text },
})
type Features = typeof features
type PaymentsTable = TanStackTable<Features, Payment>

const columnHelper = createColumnHelper<Features, Payment>()

const pageSelection = (table: PaymentsTable): CheckedState =>
  table.getIsAllPageRowsSelected() || (table.getIsSomePageRowsSelected() && 'indeterminate')
const toggleAllPageRows = (table: PaymentsTable, value: CheckedState) =>
  table.toggleAllPageRowsSelected(!!value)
const toggleRow = (row: Row<Features, Payment>, value: CheckedState) => row.toggleSelected(!!value)
const toggleSort = (column: Column<Features, Payment>) =>
  column.toggleSorting(column.getIsSorted() === 'asc')
const dollars = (value: unknown) =>
  new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD' }).format(Number(value))
const not = (value: boolean) => !value

const SelectAll: TOC<HeaderComponentSignature<Features, Payment>> = <template>
  <Checkbox
    @checked={{pageSelection @table}}
    @onCheckedChange={{fn toggleAllPageRows @table}}
    aria-label="Select all"
  />
</template>

const SelectRow: TOC<CellComponentSignature<Features, Payment>> = <template>
  <Checkbox
    @checked={{(@row.getIsSelected)}}
    @onCheckedChange={{fn toggleRow @row}}
    aria-label="Select row"
  />
</template>

const EmailHeader: TOC<HeaderComponentSignature<Features, Payment>> = <template>
  <Button @variant="ghost" {{on "click" (fn toggleSort @column)}}>
    Email
    <Icon @icon={{ArrowUpDown}} />
  </Button>
</template>

const AmountHeader = <template>
  <div class="text-right">Amount</div>
</template>

const AmountCell: TOC<CellComponentSignature<Features, Payment>> = <template>
  <div class="text-right font-medium">{{dollars (@getValue)}}</div>
</template>

const columns = columnHelper.columns([
  columnHelper.display({
    id: 'select',
    header: flexComponent(SelectAll),
    cell: flexComponent(SelectRow),
    enableSorting: false,
    enableHiding: false,
  }),
  columnHelper.accessor('status', {
    header: 'Status',
    cell: ({ row }) => row.getValue('status'),
  }),
  columnHelper.accessor('email', {
    header: flexComponent(EmailHeader),
    cell: ({ row }) => String(row.getValue('email')).toLowerCase(),
  }),
  columnHelper.accessor('amount', {
    header: flexComponent(AmountHeader),
    cell: flexComponent(AmountCell),
  }),
])

/** The state a test changes from outside. */
class State {
  @tracked data: Payment[] = FIVE
  table?: EmberTable<Features, Payment>
}

interface PaymentsSignature {
  Args: {
    state: State
    /** Own the sorting and the filters in `tableState()`s, as upstream's demo does. */
    controlled?: boolean
    initialState?: Partial<TableState<Features>>
  }
}

/** Upstream's demo, laid out with Joinery's components and the data table's parts. */
class Payments extends Component<PaymentsSignature> {
  sorting = tableState<SortingState>([])
  columnFilters = tableState<ColumnFiltersState>([])

  table = createTable(() => ({
    features,
    data: this.args.state.data,
    columns,
    initialState: this.args.initialState,
    ...(this.args.controlled && {
      onSortingChange: this.sorting.set,
      onColumnFiltersChange: this.columnFilters.set,
      state: { sorting: this.sorting.value, columnFilters: this.columnFilters.value },
    }),
  }))

  constructor(owner: Owner, args: PaymentsSignature['Args']) {
    super(owner, args)
    args.state.table = this.table
  }

  get emailFilter(): string {
    return (this.table.getColumn('email')?.getFilterValue() as string) ?? ''
  }

  filterEmails = (value: string) => this.table.getColumn('email')?.setFilterValue(value)

  get hideableColumns() {
    return this.table.getAllColumns().filter(column => column.getCanHide())
  }

  <template>
    <DataTable @table={{this.table}} @name="payments" class="w-full" as |dt|>
      <div class="flex items-center py-4">
        <Input
          placeholder="Filter emails..."
          @value={{this.emailFilter}}
          @onValueChange={{this.filterEmails}}
          {{dt.filter "email"}}
        />
        <DropdownMenu {{dt.viewOptions}} as |m|>
          <Button @variant="outline" {{m.trigger}}>Columns</Button>
          <m.Content @align="end">
            <m.Group>
              {{#each this.hideableColumns as |column|}}
                <m.CheckboxItem
                  @checked={{(column.getIsVisible)}}
                  @onCheckedChange={{column.toggleVisibility}}
                >{{column.id}}</m.CheckboxItem>
              {{/each}}
            </m.Group>
          </m.Content>
        </DropdownMenu>
      </div>
      <Table as |t|>
        <t.Header>
          {{#each (this.table.getHeaderGroups) key="id" as |headerGroup|}}
            <t.Row>
              {{#each headerGroup.headers key="id" as |header|}}
                <t.Head {{dt.head header}}>
                  {{#unless header.isPlaceholder}}
                    <this.table.FlexRender @header={{header}} />
                  {{/unless}}
                </t.Head>
              {{/each}}
            </t.Row>
          {{/each}}
        </t.Header>
        <t.Body>
          {{#let (this.table.getRowModel) as |model|}}
            {{#each model.rows key="id" as |row|}}
              <t.Row data-state={{if (row.getIsSelected) "selected"}} {{dt.row row}}>
                {{#each (row.getVisibleCells) key="id" as |cell|}}
                  <t.Cell><dt.FlexRender @cell={{cell}} /></t.Cell>
                {{/each}}
              </t.Row>
            {{else}}
              <t.Row>
                <t.Cell colspan={{columns.length}}>No results.</t.Cell>
              </t.Row>
            {{/each}}
          {{/let}}
        </t.Body>
      </Table>
      <div>
        {{#let
          (this.table.getFilteredSelectedRowModel) (this.table.getFilteredRowModel)
          as |selected filtered|
        }}
          <p data-case="count" data-test-count>{{selected.rows.length}}
            of
            {{filtered.rows.length}}
            row(s) selected.</p>
        {{/let}}
        <Button
          @name="previous"
          disabled={{not (this.table.getCanPreviousPage)}}
          {{on "click" this.table.previousPage}}
          {{dt.previousPage}}
        >Previous</Button>
        <Button
          @name="next"
          disabled={{not (this.table.getCanNextPage)}}
          {{on "click" this.table.nextPage}}
          {{dt.nextPage}}
        >Next</Button>
      </div>
    </DataTable>
  </template>
}

const countText = () =>
  (new FixtureHarness('count').elements[0]?.textContent ?? '').replace(/\s+/g, ' ').trim()

module('Integration | components | data-table', function (hooks) {
  setupRenderingTest(hooks)

  test('createTable renders each header and cell from its column definition', async function () {
    const coreOnly = tableFeatures({})
    const helper = createColumnHelper<typeof coreOnly, Payment>()
    const eq = (a: unknown, b: unknown) => a === b
    const CellArgs: TOC<CellComponentSignature<typeof coreOnly, Payment, string>> = <template>
      <span
        data-case="args"
        data-test-args
        data-row={{@row.id}}
        data-column={{@column.id}}
        data-cell={{@cell.id}}
        data-value={{(@getValue)}}
        data-same-table={{if (eq @table @context.table) "yes"}}
      >{{(@renderValue)}}</span>
    </template>
    const Direct = <template>
      <em>direct</em>
    </template>
    const simple = createTable({
      features: coreOnly,
      data: FIVE.slice(0, 2),
      columns: helper.columns([
        helper.display({ id: 'text', header: 'Text', cell: 'fixed' }),
        helper.display({ id: 'fn', header: () => 'Function', cell: ({ row }) => row.index * 10 }),
        helper.display({ id: 'none', header: 'None', cell: () => null }),
        helper.display({ id: 'bool', header: () => 'Bool', cell: () => false }),
        helper.accessor('email', { id: 'args', header: 'Args', cell: flexComponent(CellArgs) }),
        // A component given as it is, which table-core's types don't allow for, renders too.
        helper.display({ id: 'direct', header: 'Direct', cell: Direct as never }),
      ]),
    })
    // the table carries FlexRender
    await the(simple.FlexRender).should.equal(FlexRender)

    await render(
      <template>
        <Table as |t|>
          <t.Header>
            {{#each (simple.getHeaderGroups) as |group|}}
              <t.Row>
                {{#each group.headers as |header|}}
                  <t.Head><FlexRender @header={{header}} /></t.Head>
                {{/each}}
              </t.Row>
            {{/each}}
          </t.Header>
          <t.Body>
            {{#let (simple.getRowModel) as |model|}}
              {{#each model.rows as |row|}}
                <t.Row>
                  {{! Without the column visibility feature, every cell shows. }}
                  {{#each (row.getAllCells) as |cell|}}
                    <t.Cell><simple.FlexRender @cell={{cell}} /></t.Cell>
                  {{/each}}
                </t.Row>
              {{/each}}
            {{/let}}
          </t.Body>
        </Table>
      </template>,
    )
    const table = new TableHarness()
    await table.read('columns').should.eql(['Text', 'Function', 'None', 'Bool', 'Args', 'Direct'])
    await table.read('rows').should.eql([
      ['fixed', '0', '', '', 'ken99@example.com', 'direct'],
      ['fixed', '10', '', '', 'Abe45@example.com', 'direct'],
    ])
    const args = new FixtureHarness('args')
    await args.attributeOf('element', 'data-row').should.equal('0')
    await args.attributeOf('element', 'data-column').should.equal('args')
    await args.attributeOf('element', 'data-cell').should.equal('0_args')
    await args.attributeOf('element', 'data-value').should.equal('ken99@example.com')
    // @table is the context’s table
    await args.attributeOf('element', 'data-same-table').should.equal('yes')
    // a value renders as text, with nothing around it
    await the(table.cell(0, 'Function').innerHTML).should.equal('0')
    // null renders nothing
    await the(table.cell(0, 'None').innerHTML).should.equal('')
    // false renders nothing
    await the(table.cell(0, 'Bool').innerHTML).should.equal('')
    await a11yAudit()
  })

  test('it renders upstream’s data table: the root, and each part marked for its harness', async function () {
    const state = new State()
    await render(<template><Payments @state={{state}} /></template>)
    const payments = new DataTableHarness('payments')

    await payments.tagNameOf().should.equal('div')
    await payments.classesOf().should.include('w-full')
    await payments.attributeOf('element', 'data-test-jn').should.equal('data-table')
    await payments.attributeOf('element', 'data-test-jn-name').should.equal('payments')
    // it adds no styles of its own
    await payments.attributeOf('element', 'data-slot').should.be.null()
    const id = payments.element.id
    // it has an id, which its parts name
    await the(Boolean(id)).should.be.true()

    await payments.read('columnIds').should.eql(['select', 'status', 'email', 'amount'])
    await payments.read('columns').should.eql(['', 'Status', 'Email', 'Amount'])
    await payments.read('rowIds').should.eql(['0', '1', '2', '3', '4'])
    await payments
      .read('column', 'email')
      .should.eql([
        'ken99@example.com',
        'abe45@example.com',
        'monserrat44@example.com',
        'silas22@example.com',
        'carmella@example.com',
      ])
    await payments
      .read('column', 'Amount')
      .should.eql(['$316.00', '$242.00', '$837.00', '$874.00', '$721.00'])
    await the(payments.cell(4, 'status').textContent).should.equal('failed')

    for (const element of [
      ...payments.headElements,
      ...payments.rowElements,
      payments.filterInput('email'),
      payments.previousPageButton!,
      payments.nextPageButton!,
      payments.viewOptions.element,
    ]) {
      await payments.attributeOf(element, 'data-test-jn-owner').should.equal(id)
    }
    // still Table’s header cell
    await payments.classesOf(payments.head('email')).should.include('jn-table-head')
    // still Table’s row
    await payments.classesOf(payments.row(0)).should.include('jn-table-row')
    // unsorted
    await payments.attributeOf(payments.head('email'), 'aria-sort').should.be.null()
    await payments.attributeOf(payments.head('email'), 'colspan').should.be.null()
    await payments.read('isEmpty').should.be.false()
    await payments.read('emptyText').should.equal(null)
    // its table is the TableHarness inside
    await the(payments.table.rowCount).should.equal(5)
    await a11yAudit()
  })

  test('@as renders another tag, and a caller’s id is the one its parts name', async function () {
    const table = createTable({ features, data: FIVE, columns })
    await render(
      <template>
        <DataTable @table={{table}} @as="section" id="mine" aria-label="Payments" as |dt|>
          <Table as |t|>
            <t.Body>
              {{#let (table.getRowModel) as |model|}}
                {{#each model.rows as |row|}}
                  <t.Row {{dt.row row}}>
                    <t.Cell>{{row.id}}</t.Cell>
                  </t.Row>
                {{/each}}
              {{/let}}
            </t.Body>
          </Table>
        </DataTable>
      </template>,
    )
    const harness = new DataTableHarness()
    await harness.tagNameOf().should.equal('section')
    await harness.attributeOf('element', 'id').should.equal('mine')
    await harness.attributeOf(harness.row(0), 'data-test-jn-owner').should.equal('mine')
    await harness.read('rowIds').should.eql(['0', '1', '2', '3', '4'])
    await a11yAudit()
  })

  test('sorting: a header’s button sorts by its column, and its cell says how in aria-sort', async function () {
    const state = new State()
    await render(<template><Payments @state={{state}} /></template>)
    const payments = new DataTableHarness('payments')
    await payments.read('sortedBy').should.equal(null)
    await payments.read('sortOf', 'email').should.equal('none')

    await payments.sort('email')
    await payments.read('sortOf', 'email').should.equal('ascending')
    await payments.attributeOf(payments.head('email'), 'aria-sort').should.equal('ascending')
    await payments.read('sortedBy').should.eql({ column: 'email', direction: 'ascending' })
    await payments
      .read('column', 'email')
      .should.eql([
        'abe45@example.com',
        'carmella@example.com',
        'ken99@example.com',
        'monserrat44@example.com',
        'silas22@example.com',
      ])

    await payments.sort('Email')
    await payments.read('sortOf', 'email').should.equal('descending')
    await the(payments.column('email').at(0)).should.eql('silas22@example.com')
    for (const other of ['select', 'status', 'amount']) {
      // the other column isn’t sorted
      await payments.attributeOf(payments.head(other), 'aria-sort').should.be.null()
    }

    // Sorting by another column moves aria-sort to it: ARIA wants it on one header at a time.
    state.table!.setSorting([
      { id: 'amount', desc: false },
      { id: 'email', desc: true },
    ])
    await settled()
    await payments.read('sortOf', 'amount').should.equal('ascending')
    // only the first sort is announced
    await payments.read('sortOf', 'email').should.equal('none')
    await payments
      .read('column', 'amount')
      .should.eql(['$242.00', '$316.00', '$721.00', '$837.00', '$874.00'])
    // table.state is the whole state
    await the(state.table!.state.sorting).should.have.length(2)
    await a11yAudit()
  })

  test('filtering: the filter narrows the rows, and an empty table says so', async function () {
    const state = new State()
    await render(<template><Payments @state={{state}} /></template>)
    const payments = new DataTableHarness('payments')

    await payments.filter('ken')
    await payments.read('filterValue', 'email').should.equal('ken')
    // the first filter, without a column
    await payments.read('filterValue').should.equal('ken')
    await payments.read('column', 'email').should.eql(['ken99@example.com'])
    await the(state.table!.state.columnFilters).should.eql([{ id: 'email', value: 'ken' }])

    await payments.filter('nobody')
    await payments.read('isEmpty').should.be.true()
    await payments.read('rowCount').should.equal(0)
    await payments.read('emptyText').should.equal('No results.')

    await payments.filter('')
    await payments.read('rowCount').should.equal(5)
    // an empty filter goes away
    await the(state.table!.state.columnFilters).should.eql([])
    await a11yAudit()
  })

  test('pagination: ten rows a page, with previous and next', async function () {
    const state = new State()
    state.data = TWELVE
    await render(<template><Payments @state={{state}} /></template>)
    const payments = new DataTableHarness('payments')

    await payments.read('rowCount').should.equal(10)
    await payments.read('canPreviousPage').should.be.false()
    await payments.read('canNextPage').should.be.true()
    await payments.attributeOf('previousPageButton', 'disabled').should.not.be.null()

    await payments.nextPage()
    await payments.read('column', 'email').should.eql(['user11@example.com', 'user12@example.com'])
    await payments.read('canPreviousPage').should.be.true()
    await payments.read('canNextPage').should.be.false()
    await payments.attributeOf('nextPageButton', 'disabled').should.not.be.null()

    await payments.previousPage()
    await payments.read('rowCount').should.equal(10)
    await the(payments.column('email')[0]).should.equal('user01@example.com')

    // A filter that changes the rows goes back to the first page, after the render that saw it.
    await payments.nextPage()
    await payments.filter('user1')
    // back on the first page
    await the(state.table!.state.pagination.pageIndex).should.equal(0)
    await payments
      .read('column', 'email')
      .should.eql(['user10@example.com', 'user11@example.com', 'user12@example.com'])
    await a11yAudit()
  })

  test('selection: each row’s checkbox selects it, and the header’s selects the page', async function () {
    const state = new State()
    await render(<template><Payments @state={{state}} /></template>)
    const payments = new DataTableHarness('payments')

    await payments.read('selectedRows').should.eql([])
    await the(payments.selectAll!.state).should.equal('unchecked')
    await the(payments.rowCheckbox(0)!.label).should.equal('Select row')
    await the(payments.selectAll!.label).should.equal('Select all')
    await the(countText()).should.equal('0 of 5 row(s) selected.')

    await payments.toggleRow(1)
    await payments.read('selectedRows').should.eql([1])
    await payments.read('isSelected', 1).should.be.true()
    await payments.attributeOf(payments.row(1), 'data-state').should.equal('selected')
    await payments.attributeOf(payments.row(0), 'data-state').should.be.null()
    await the(payments.selectAll!.state).should.equal('indeterminate')
    await the(countText()).should.equal('1 of 5 row(s) selected.')

    await payments.toggleAll()
    await payments.read('selectedRows').should.eql([0, 1, 2, 3, 4])
    await the(payments.selectAll!.state).should.equal('checked')
    await the(Object.keys(state.table!.state.rowSelection)).should.eql(['0', '1', '2', '3', '4'])

    await payments.toggleAll()
    await payments.read('selectedRows').should.eql([])

    // Selection follows the row, not its place: sorting keeps it.
    await payments.toggleRow(0)
    await payments.sort('email')
    // ken99 moved to third
    await payments.read('selectedRows').should.eql([2])
    await a11yAudit()
  })

  test('column visibility: the column menu shows and hides the columns that can hide', async function () {
    const state = new State()
    await render(<template><Payments @state={{state}} /></template>)
    const payments = new DataTableHarness('payments')

    await the(await payments.columnOptions()).should.eql(['status', 'email', 'amount'])
    await the(payments.viewOptions.isChecked('status')).should.be.true()
    await payments.viewOptions.close()

    await payments.toggleColumn('status')
    await payments.read('isColumnShown', 'status').should.be.false()
    await payments.read('columnIds').should.eql(['select', 'email', 'amount'])
    // its cells go too
    await the(payments.rows[0]!).should.have.length(3)
    // by id, where it is now
    await the(payments.column('email')[0]).should.eql('ken99@example.com')
    await payments.viewOptions.open()
    await the(payments.viewOptions.isChecked('status')).should.be.false()
    await payments.viewOptions.close()

    await payments.toggleColumn('status')
    await payments.read('isColumnShown', 'status').should.be.true()
    await payments.read('columnIds').should.eql(['select', 'status', 'email', 'amount'])
    await a11yAudit()
  })

  test('controlled: the state it is given wins, and changes come back through on<Slice>Change', async function () {
    const state = new State()
    await render(<template><Payments @state={{state}} @controlled={{true}} /></template>)
    const payments = new DataTableHarness('payments')
    const given = () => state.table!.options as unknown as { state: { sorting: SortingState } }
    await the(given().state.sorting).should.eql([])

    await payments.sort('email')
    // set through tableState
    await the(given().state.sorting).should.eql([{ id: 'email', desc: false }])
    await payments.read('sortOf', 'email').should.equal('ascending')

    await payments.filter('ilas')
    await the(state.table!.state.columnFilters).should.eql([{ id: 'email', value: 'ilas' }])
    await payments.read('column', 'email').should.eql(['silas22@example.com'])
    await a11yAudit()
  })

  test('uncontrolled: it keeps its own state, starting from initialState', async function () {
    const state = new State()
    const initialState = { sorting: [{ id: 'amount', desc: true }] }
    await render(<template><Payments @state={{state}} @initialState={{initialState}} /></template>)
    const payments = new DataTableHarness('payments')
    await payments.read('sortOf', 'amount').should.equal('descending')
    await payments
      .read('column', 'amount')
      .should.eql(['$874.00', '$837.00', '$721.00', '$316.00', '$242.00'])

    state.table!.resetSorting()
    await settled()
    // reset goes back to initialState
    await payments.read('sortOf', 'amount').should.equal('descending')
    state.table!.resetSorting(true)
    await settled()
    // and with true, to no sort at all
    await payments.read('sortedBy').should.equal(null)
    await a11yAudit()
  })

  test('its options follow what they read: new data re-renders the rows', async function () {
    const state = new State()
    await render(<template><Payments @state={{state}} /></template>)
    const payments = new DataTableHarness('payments')
    await payments.toggleRow(0)

    state.data = [...FIVE, { id: 'new', amount: 1, status: 'pending', email: 'new@example.com' }]
    await rerender()
    await payments.read('rowCount').should.equal(6)
    await the(payments.column('email').at(-1)).should.equal('new@example.com')
    // its state stays
    await payments.read('selectedRows').should.eql([0])

    state.data = []
    await rerender()
    await payments.read('emptyText').should.equal('No results.')
    await a11yAudit()
  })

  test('setOptions changes what it is given, on top of the options function', async function () {
    const state = new State()
    await render(<template><Payments @state={{state}} /></template>)
    const payments = new DataTableHarness('payments')

    await the(state.table!.getColumn('email')!.getCanSort()).should.be.true()
    state.table!.setOptions(previous => ({ ...previous, manualSorting: true }))
    await settled()
    await the(state.table!.options.manualSorting).should.be.true()
    await payments.sort('email')
    // the sort is set
    await payments.read('sortOf', 'email').should.equal('ascending')
    // but the rows are left as they came: sorting is manual now
    await the(payments.column('email')[0]).should.equal('ken99@example.com')

    state.data = FIVE.slice(0, 2)
    await rerender()
    // what the function reads still follows
    await payments.read('rowCount').should.equal(2)
    await a11yAudit()
  })

  test('keyboard: every control is a native one in the tab order, in reading order', async function () {
    const state = new State()
    await render(<template><Payments @state={{state}} /></template>)
    const payments = new DataTableHarness('payments')

    const order = tabOrder(payments.element)
    // the filter first
    await the(order[0]).should.equal(payments.filterInput('email'))
    // then the column menu
    await the(order[1]).should.equal(payments.viewOptions.trigger)
    // then select all
    await the(order[2]).should.equal(payments.selectAll!.element)
    // then the sort button
    await the(order[3]).should.equal(payments.sortButton('email'))
    // then each row
    await the(order[4]).should.equal(payments.rowCheckbox(0)!.element)
    // a native <button>: Enter and Space sort (APG sortable table)
    await the(Boolean(payments.sortButton('email') instanceof HTMLButtonElement)).should.be.true()
    // a disabled page button is skipped
    await the(Boolean(order.includes(payments.previousPageButton!))).should.be.false()

    // A row's checkbox takes focus with Tab, and keeps it while its row re-renders.
    payments.filterInput('email').focus()
    await tab()
    await tab()
    await tab()
    await tab()
    await payments.isFocusedAt(payments.rowCheckbox(0)!.element).should.be.true()
    // Enter does nothing to a checkbox (APG)
    await the(await pressKey('Enter')).should.be.true()
    await payments.rowCheckbox(0)!.click()
    // still focused after it re-rendered
    await payments.isFocusedAt(payments.rowCheckbox(0)!.element).should.be.true()
    await payments.read('isSelected', 0).should.be.true()

    // The sort button: focus stays on it as the rows reorder.
    const sort = new ButtonHarness({ within: payments.head('email') })
    await sort.focus()
    await sort.click()
    await sort.read('isFocused').should.be.true()
    await payments.read('sortOf', 'email').should.equal('ascending')
    await a11yAudit()
  })

  test('right to left: the columns run from the right, and the parts are the same', async function () {
    const state = new State()
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Payments @state={{state}} />
        </DirectionProvider>
      </template>,
    )
    const payments = new DataTableHarness('payments')
    const [select, , , amount] = payments.columnHeads
    // the first column is at the right
    await the(
      select!.getBoundingClientRect().left > amount!.getBoundingClientRect().left,
    ).should.be.true()
    await the(getComputedStyle(payments.head('status')).textAlign).should.equal('start')
    await the(getComputedStyle(payments.table.table).direction).should.equal('rtl')
    await payments.sort('email')
    await payments.read('sortOf', 'email').should.equal('ascending')
    // reading order
    await payments.read('columnIds').should.eql(['select', 'status', 'email', 'amount'])
    await a11yAudit()
  })

  test('emberReactivity() makes a table of table-core’s own constructTable() tracked', async function () {
    const bareFeatures = tableFeatures({
      coreReactivityFeature: emberReactivity(),
      rowSortingFeature,
      sortedRowModel: createSortedRowModel(),
      sortFns: { alphanumeric: sortFn_alphanumeric, text: sortFn_text },
    })
    const bareColumns = createColumnHelper<typeof bareFeatures, Payment>()
    const bare = constructTable({
      features: bareFeatures,
      data: FIVE,
      columns: bareColumns.columns([bareColumns.accessor('email', { header: 'Email' })]),
    })
    const sorting = tableState<SortingState>([])
    await render(
      <template>
        <ol>
          {{#let (bare.getRowModel) as |model|}}
            {{#each model.rows as |row|}}
              <li data-case="email" data-test-email>{{row.original.email}}</li>
            {{/each}}
          {{/let}}
        </ol>
        <p data-case="sorting" data-test-sorting>{{sorting.value.length}}</p>
      </template>,
    )
    const emails = () => new FixtureHarness('email').elements.map(item => item.textContent)
    await the(emails()[0]).should.equal('ken99@example.com')
    bare.setSorting([{ id: 'email', desc: true }])
    await settled()
    // its state is tracked
    await the(emails()[0]).should.equal('Silas22@example.com')

    sorting.set([{ id: 'email', desc: false }])
    sorting.set(old => [...old, { id: 'amount', desc: true }])
    await settled()
    // tableState takes values and updaters
    await new FixtureHarness('sorting').textOf().should.equal('2')
    await a11yAudit()
  })

  test('the harness says what is missing', async function (assert) {
    const table = createTable({ features, data: FIVE, columns })
    await render(
      <template>
        <DataTable @table={{table}} as |dt|>
          <Table as |t|>
            <t.Header>
              {{#each (table.getHeaderGroups) as |group|}}
                <t.Row>
                  {{#each group.headers as |header|}}
                    <t.Head {{dt.head header}}>{{header.id}}</t.Head>
                  {{/each}}
                </t.Row>
              {{/each}}
            </t.Header>
            <t.Body>
              {{#let (table.getRowModel) as |model|}}
                {{#each model.rows as |row|}}
                  <t.Row data-state={{if (row.getIsSelected) "selected"}} {{dt.row row}}>
                    <t.Cell>{{row.id}}</t.Cell>
                  </t.Row>
                {{/each}}
              {{/let}}
            </t.Body>
          </Table>
        </DataTable>
      </template>,
    )
    const harness = new DataTableHarness()
    assert.throws(() => harness.filterInput(), /no filter in data-table/)
    assert.throws(() => harness.filterInput('email'), /no filter for "email"/)
    assert.throws(() => harness.head('nope'), /no column "nope".*"select", "status"/)
    assert.throws(() => harness.sortButton('status'), /has no sort button/)
    assert.throws(() => harness.row(9), /no row 9 .*it has 5/)
    assert.throws(() => harness.viewOptions, /no column menu/)
    await harness.read('rowCheckbox', 0).should.equal(null)
    await harness.read('selectAll').should.equal(null)
    // no page buttons: nowhere to go
    await harness.read('canNextPage').should.be.false()
    await assert.rejects(harness.nextPage(), /no next page button/)

    // Without checkboxes, a row's selection is its data-state.
    table.getRow('2').toggleSelected(true)
    await settled()
    await harness.read('selectedRows').should.eql([2])
    await a11yAudit()
  })
})
