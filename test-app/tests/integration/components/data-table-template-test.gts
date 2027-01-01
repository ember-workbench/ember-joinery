import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender, resetOnerror, setupOnerror } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { array, fn, hash } from '@ember/helper'
import { on } from '@ember/modifier'
import { modifier } from 'ember-modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ArrowUpDown } from 'lucide'
import { Badge, Button, Icon, Input } from '@ember-joinery/ember'
import {
  DataTable,
  createColumnHelper,
  createSortedRowModel,
  createTable,
  defaultFeatures,
  rowSortingFeature,
  sortFn_alphanumeric,
  sortFn_text,
  tableFeatures,
  type ColumnDef,
  type SortingState,
  type Table,
  type TableState,
} from '@ember-joinery/data-table'
import { DataTableHarness } from '@ember-joinery/data-table/test-support'
import { ButtonHarness, the } from '@ember-joinery/test-support'
import { Payments } from 'test-app/tests/helpers/harnesses/components/data-table-template'

interface Payment {
  id: string
  amount: number
  status: 'pending' | 'processing' | 'success' | 'failed'
  email: string
  customer: { name: string }
}

/** Upstream's five payments, each with a customer. */
const FIVE: Payment[] = [
  { id: 'm5gr84i9', amount: 316, status: 'success', email: 'ken99@example.com' },
  { id: '3u1reuv4', amount: 242, status: 'success', email: 'Abe45@example.com' },
  { id: 'derv1ws0', amount: 837, status: 'processing', email: 'Monserrat44@example.com' },
  { id: '5kma53ae', amount: 874, status: 'success', email: 'Silas22@example.com' },
  { id: 'bhqecj4p', amount: 721, status: 'failed', email: 'carmella@example.com' },
].map((payment, index) => ({
  ...payment,
  status: payment.status as Payment['status'],
  customer: { name: `Customer ${index + 1}` },
}))

/** Twelve, for two pages of ten. */
const TWELVE: Payment[] = Array.from({ length: 12 }, (_, index) => ({
  id: `p${index + 1}`,
  amount: (index + 1) * 10,
  status: index % 2 ? 'pending' : 'success',
  email: `user${String(index + 1).padStart(2, '0')}@example.com`,
  customer: { name: `Customer ${index + 1}` },
}))

const NONE: Payment[] = []

const dollars = (value: number) =>
  new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD' }).format(value)
const lower = (value: string) => value.toLowerCase()
const byId = (payment: Payment) => payment.id
const not = (value: boolean) => !value

/**
 * A plain copy of the table's state, for `eql`: it compares prototypes, which assert.deepEqual
 * did not, and the table's state objects are not plain.
 */
const asPlain = <T,>(value: T): T => JSON.parse(JSON.stringify(value)) as T

/** What `console.warn` logs while `fn` runs. */
async function warningsOf(fn: () => Promise<void>): Promise<string[]> {
  const warnings: string[] = []
  const original = console.warn
  console.warn = (...args: unknown[]) => warnings.push(args.map(String).join(' '))
  try {
    await fn()
  } finally {
    console.warn = original
  }
  return warnings
}

module('Integration | components | data-table | template form', function (hooks) {
  setupRenderingTest(hooks)

  hooks.afterEach(function () {
    resetOnerror()
  })

  test('@data and t.Column render the table, with text cells', async function () {
    await render(
      <template>
        <DataTable @data={{FIVE}} @name="payments" as |t|>
          <t.Column @id="status" @label="Status" />
          <t.Column @id="email" @label="Email" @format={{lower}} />
          <t.Column @id="customer" @field="customer.name" @label="Customer" />
        </DataTable>
      </template>,
    )
    const payments = new DataTableHarness('payments')
    await payments.read('columnIds').should.eql(['status', 'email', 'customer'])
    await payments.read('columns').should.eql(['Status', 'Email', 'Customer'])
    await payments.read('rowCount').should.equal(5)
    await the(payments.rows[1]).should.eql(['success', 'abe45@example.com', 'Customer 2'])
    await payments
      .read('column', 'customer')
      .should.eql(['Customer 1', 'Customer 2', 'Customer 3', 'Customer 4', 'Customer 5'])
    // it renders Joinery's Table
    await payments.classesOf(payments.table.table).should.include('jn-table')
    await a11yAudit()
  })

  test('@value reads the value from the row', async function () {
    const initial = (payment: Payment) => payment.email.charAt(0).toUpperCase()
    await render(
      <template>
        <DataTable @data={{FIVE}} @name="payments" as |t|>
          <t.Column @id="initial" @label="Initial" @value={{initial}} />
        </DataTable>
      </template>,
    )
    await new DataTableHarness('payments')
      .read('column', 'initial')
      .should.eql(['K', 'A', 'M', 'S', 'C'])
    await a11yAudit()
  })

  test('@format and @align: the text of a cell, and where its header and cells put it', async function () {
    await render(
      <template>
        <DataTable @data={{FIVE}} @name="payments" as |t|>
          <t.Column @id="amount" @label="Amount" @format={{dollars}} @align="end" @size={{120}} />
        </DataTable>
      </template>,
    )
    const payments = new DataTableHarness('payments')
    await payments
      .read('column', 'amount')
      .should.eql(['$316.00', '$242.00', '$837.00', '$874.00', '$721.00'])
    await payments.attributeOf(payments.head('amount'), 'data-align').should.equal('end')
    await payments.attributeOf(payments.head('amount'), 'style').should.equal('width: 120px')
    await payments.attributeOf(payments.cell(0, 'amount'), 'data-align').should.equal('end')
    await payments.styleOf(payments.cell(0, 'amount'), 'text-align').should.equal('end')
    await a11yAudit()
  })

  test('the first render is whole: each cell block renders once, with no second render', async function () {
    let renders = 0
    const count = () => {
      renders += 1
      return ''
    }
    await render(
      <template>
        <DataTable @data={{FIVE}} @name="payments" as |t|>
          <t.Column @id="status" @label="Status">
            <:cell as |c|>{{count}}{{c.value}}</:cell>
          </t.Column>
          <t.Column @id="email" @label="Email" />
        </DataTable>
      </template>,
    )
    // one render of the block for each of the 5 rows
    await the(renders).should.equal(5)
    await new DataTableHarness('payments')
      .read('column', 'status')
      .should.eql(['success', 'success', 'processing', 'success', 'failed'])
    await a11yAudit()
  })

  test('the columns keep the template order: an if and an each add a column in its place', async function () {
    class State {
      @tracked showStatus = false
      @tracked extra = ['amount']
    }
    const state = new State()
    await render(
      <template>
        <DataTable @data={{FIVE}} @name="payments" as |t|>
          {{#if state.showStatus}}
            <t.Column @id="status" @label="Status" />
          {{/if}}
          <t.Column @id="email" @label="Email" />
          {{#each state.extra as |id|}}
            <t.Column @id={{id}} @label={{id}} />
          {{/each}}
          <t.Column @id="customer" @field="customer.name" @label="Customer" />
        </DataTable>
      </template>,
    )
    const payments = new DataTableHarness('payments')
    await payments.read('columnIds').should.eql(['email', 'amount', 'customer'])

    state.showStatus = true
    await rerender()
    await payments.read('columnIds').should.eql(['status', 'email', 'amount', 'customer'])

    state.extra = ['amount', 'id']
    await rerender()
    await payments.read('columnIds').should.eql(['status', 'email', 'amount', 'id', 'customer'])

    state.showStatus = false
    await rerender()
    await payments.read('columnIds').should.eql(['email', 'amount', 'id', 'customer'])
    await a11yAudit()
  })

  test('two columns with one id: a development error with the id and the name', async function () {
    class State {
      @tracked twice = false
    }
    const state = new State()
    const errors: string[] = []
    setupOnerror(error => errors.push(error.message))
    await render(
      <template>
        <DataTable @data={{FIVE}} @name="payments" as |t|>
          <t.Column @id="email" @label="Email" />
          {{#if state.twice}}
            {{! eslint-disable-next-line ember/template-no-duplicate-id -- The test is about two columns with one id. }}
            <t.Column @id="email" @label="Email again" />
          {{/if}}
        </DataTable>
      </template>,
    )
    state.twice = true
    await rerender()
    state.twice = false
    await rerender()
    await the(errors).should.eql([
      'Joinery data table "payments": two columns have the id "email". Give each column an @id of its own.',
    ])
    await new DataTableHarness('payments').read('columnIds').should.eql(['email'])
  })

  test('@table with @data: a development error', async function () {
    class State {
      @tracked both = false
    }
    const state = new State()
    const table = createTable({ features: defaultFeatures, data: FIVE, columns: [] })
    const errors: string[] = []
    setupOnerror(error => errors.push(error.message))
    await render(
      <template>
        <DataTable @table={{if state.both table}} @data={{FIVE}} @name="payments" as |t|>
          <t.Column @id="email" @label="Email" />
        </DataTable>
      </template>,
    )
    state.both = true
    await rerender()
    state.both = false
    await rerender()
    await the(errors).should.eql([
      'Joinery data table "payments": give @table or @data, not both. With @table, you write the table in the block. With @data, the data table makes the table from the columns that its block declares.',
    ])
    await new DataTableHarness('payments').read('columnIds').should.eql(['email'])
  })

  test('<:cell> renders in the cell that the table owns, with the value and the row', async function () {
    await render(
      <template>
        <DataTable @data={{FIVE}} @name="payments" as |t|>
          <t.Column @id="status" @label="Status">
            <:cell as |c|>
              <Badge @variant="outline" data-row={{c.row.id}}>{{c.value}}</Badge>
            </:cell>
          </t.Column>
          <t.Column @id="email" @label="Email">
            <:cell as |c|><span class="lowercase">{{c.row.email}}</span></:cell>
          </t.Column>
          <t.Column @id="amount" @label="Amount" />
        </DataTable>
      </template>,
    )
    const payments = new Payments('payments')
    const badge = payments.badgeIn(0)
    await payments.textOf(badge).should.equal('success')
    await payments.attributeOf(badge, 'data-row').should.equal('m5gr84i9')
    await payments.textOf(payments.lowercaseEmailIn(1)).should.equal('Abe45@example.com')
    await the(payments.rows[2]).should.eql(['processing', 'Monserrat44@example.com', '837'])
    // only the block of its own column
    await payments.read('badgeCountIn', 0).should.equal(1)
    await a11yAudit()
  })

  test('@sortable: the table renders the sort button and aria-sort, also around a <:header> block', async function () {
    await render(
      <template>
        <DataTable @data={{FIVE}} @name="payments" as |t|>
          <t.Column @id="status" @label="Status" />
          <t.Column @id="email" @label="Email" @sortable={{true}} />
          <t.Column @id="amount" @label="Amount" @sortable={{true}} @align="end">
            <:header as |h|><span class="text-right" data-label={{h.label}}>Total</span></:header>
          </t.Column>
        </DataTable>
      </template>,
    )
    const payments = new Payments('payments')
    await payments.read('columns').should.eql(['Status', 'Email', 'Total'])
    // no button without @sortable
    await payments.locate(payments.headButton('status')).should.be.absent()
    await payments.textOf(payments.sortButton('email')).should.equal('Email')
    // the sort icon
    await payments.locate(payments.sortIcon('email')).should.not.be.absent()
    await payments.textOf(payments.headerBlockIn('amount', 'Amount')).should.equal('Total')

    await payments.sort('email')
    await payments.read('sortOf', 'email').should.equal('ascending')
    await payments
      .read('column', 'email')
      .should.eql([
        'Abe45@example.com',
        'carmella@example.com',
        'ken99@example.com',
        'Monserrat44@example.com',
        'Silas22@example.com',
      ])
    await payments.sort('amount')
    await payments.read('sortOf', 'amount').should.equal('ascending')
    await payments.read('sortOf', 'email').should.equal('none')
    await payments.sort('amount')
    await payments.read('sortOf', 'amount').should.equal('descending')
    await payments.read('column', 'amount').should.eql(['874', '837', '721', '316', '242'])
    await a11yAudit()
  })

  test('a <:header> block with no @sortable renders in the header cell', async function () {
    await render(
      <template>
        <DataTable @data={{FIVE}} @name="payments" as |t|>
          <t.Column @id="actions" @label="Actions" @value={{byId}}>
            <:header as |h|><span class="sr-only">{{h.label}}</span></:header>
            <:cell as |c|><Button @variant="ghost">Open {{c.value}}</Button></:cell>
          </t.Column>
        </DataTable>
      </template>,
    )
    const payments = new Payments('payments')
    await payments.textOf(payments.srOnlyLabelIn('actions')).should.equal('Actions')
    await payments.locate(payments.headButton('actions')).should.be.absent()
    await payments.textOf(payments.cellButton(0, 'actions')).should.equal('Open m5gr84i9')
    await a11yAudit()
  })

  test('t.SelectionColumn: a select-all checkbox and a checkbox in each row', async function () {
    await render(
      <template>
        <DataTable @data={{FIVE}} @name="payments" as |t|>
          <t.SelectionColumn />
          <t.Column @id="email" @label="Email" />
        </DataTable>
      </template>,
    )
    const payments = new DataTableHarness('payments')
    await payments.read('columnIds').should.eql(['select', 'email'])
    await payments.selectAll!.attributeOf('element', 'aria-label').should.equal('Select all')
    await payments.rowCheckbox(0)!.attributeOf('element', 'aria-label').should.equal('Select row')

    await payments.toggleRow(1)
    await payments.read('selectedRows').should.eql([1])
    await payments.attributeOf(payments.row(1), 'data-state').should.equal('selected')
    await the(payments.selectAll!.state).should.equal('indeterminate')

    await payments.toggleAll()
    await payments.read('selectedRows').should.eql([0, 1, 2, 3, 4])
    await the(payments.selectAll!.isChecked).should.be.true()

    await payments.toggleAll()
    await payments.read('selectedRows').should.eql([])
    await a11yAudit()
  })

  test('t.SelectionColumn takes its names and its id', async function () {
    await render(
      <template>
        <DataTable @data={{FIVE}} @name="payments" as |t|>
          <t.SelectionColumn
            @id="pick"
            @selectAllLabel="Pick every payment"
            @selectRowLabel="Pick payment"
          />
          <t.Column @id="email" @label="Email" />
        </DataTable>
      </template>,
    )
    const payments = new DataTableHarness('payments')
    await payments.read('columnIds').should.eql(['pick', 'email'])
    await payments
      .selectAll!.attributeOf('element', 'aria-label')
      .should.equal('Pick every payment')
    await payments.rowCheckbox(0)!.attributeOf('element', 'aria-label').should.equal('Pick payment')
    await a11yAudit()
  })

  test('the blocks around the table: <:columns>, <:toolbar>, <:footer>', async function () {
    const emailFilter = (table: Table<typeof defaultFeatures, Payment>) =>
      (table.getColumn('email')?.getFilterValue() as string) ?? ''
    const filterEmails = (table: Table<typeof defaultFeatures, Payment>, value: string) =>
      table.getColumn('email')?.setFilterValue(value)
    await render(
      <template>
        <DataTable @data={{TWELVE}} @name="payments" @tableClass="rounded-md border">
          <:columns as |t|>
            <t.Column @id="email" @label="Email" @filter="includesString" />
            <t.Column @id="amount" @label="Amount" />
          </:columns>
          <:toolbar as |dt|>
            <div class="flex items-center py-4">
              <Input
                placeholder="Filter emails..."
                aria-label="Filter emails"
                @value={{emailFilter dt.table}}
                @onValueChange={{fn filterEmails dt.table}}
                {{dt.filter "email"}}
              />
            </div>
          </:toolbar>
          <:footer as |dt|>
            <div class="flex items-center justify-end space-x-2 py-4">
              <Button
                disabled={{not (dt.table.getCanPreviousPage)}}
                {{on "click" dt.table.previousPage}}
                {{dt.previousPage}}
              >Previous</Button>
              <Button
                disabled={{not (dt.table.getCanNextPage)}}
                {{on "click" dt.table.nextPage}}
                {{dt.nextPage}}
              >Next</Button>
            </div>
          </:footer>
        </DataTable>
      </template>,
    )
    const payments = new Payments('payments')
    await payments.read('columnIds').should.eql(['email', 'amount'])
    // the default features paginate by ten
    await payments.read('rowCount').should.equal(10)
    // @tableClass
    await payments.locate('tableFrame').should.not.be.absent()
    await payments.read('canPreviousPage').should.be.false()
    await payments.read('canNextPage').should.be.true()

    await payments.nextPage()
    await payments.read('column', 'email').should.eql(['user11@example.com', 'user12@example.com'])

    await payments.previousPage()
    await payments.filter('user1')
    await payments.read('filterValue').should.equal('user1')
    await payments
      .read('column', 'email')
      .should.eql(['user10@example.com', 'user11@example.com', 'user12@example.com'])
    await a11yAudit()
  })

  test('<:empty> shows when no row matches, else "No results."', async function () {
    await render(
      <template>
        <DataTable @data={{NONE}} @name="default" as |t|>
          <t.Column @id="email" @label="Email" />
        </DataTable>
        <DataTable @data={{NONE}} @name="custom">
          <:columns as |t|>
            {{! eslint-disable-next-line ember/template-no-duplicate-id -- It is the id of a column in another table. }}
            <t.Column @id="email" @label="Email" />
            <t.Column @id="amount" @label="Amount" />
          </:columns>
          <:empty>No payments yet.</:empty>
        </DataTable>
      </template>,
    )
    await new DataTableHarness('default').read('emptyText').should.equal('No results.')
    const custom = new Payments('custom')
    await custom.read('emptyText').should.equal('No payments yet.')
    await custom.attributeOf('firstBodyCell', 'colspan').should.equal('2')
    await a11yAudit()
  })

  test('<:bodyEnd>: a last row over all the columns, such as a sentinel', async function () {
    await render(
      <template>
        <DataTable @data={{FIVE}} @name="payments">
          <:columns as |t|>
            <t.Column @id="status" @label="Status" />
            <t.Column @id="email" @label="Email" />
          </:columns>
          <:bodyEnd><span data-sentinel>Loading more…</span></:bodyEnd>
        </DataTable>
      </template>,
    )
    const payments = new Payments('payments')
    // the last row is not a row of data
    await payments.read('rowCount').should.equal(5)
    await payments.textOf('sentinel').should.equal('Loading more…')
    await payments.attributeOf('lastBodyCell', 'colspan').should.equal('2')
    await a11yAudit()
  })

  test('a sentinel in <:bodyEnd> appends the next page to @data; the harness scrolls to the end', async function () {
    const all = Array.from({ length: 36 }, (_, index) => ({
      ...TWELVE[index % 12]!,
      id: `p${index + 1}`,
    }))
    class Feed {
      @tracked payments = all.slice(0, 12)
      get done() {
        return this.payments.length >= all.length
      }
      more = () => {
        if (!this.done) this.payments = all.slice(0, this.payments.length + 12)
      }
    }
    const feed = new Feed()
    const sentinel = modifier((element: Element, [onSeen]: [() => void]) => {
      const observer = new IntersectionObserver(entries => {
        if (entries.some(entry => entry.isIntersecting)) onSeen()
      })
      observer.observe(element)
      return () => observer.disconnect()
    })
    const features = tableFeatures({})
    await render(
      <template>
        <div style="height: 10rem; overflow: auto" role="region" tabindex="0" aria-label="Payments">
          <DataTable @data={{feed.payments}} @features={{features}} @name="payments">
            <:columns as |t|>
              <t.Column @id="id" @label="Payment" />
              <t.Column @id="email" @label="Email" />
            </:columns>
            <:bodyEnd>
              {{#if feed.done}}
                <p>No more payments.</p>
              {{else}}
                <p {{sentinel feed.more}}>Loading more…</p>
              {{/if}}
            </:bodyEnd>
          </DataTable>
        </div>
      </template>,
    )
    const payments = new Payments('payments')
    // no pagination: the table shows every row of @data
    await payments.read('rowCount').should.equal(12)
    await payments.scrollToEnd()
    // the sentinel loaded each page as it came into view
    await payments.read('rowCount').should.equal(36)
    await the(payments.column('id').at(-1)).should.equal('p36')
    await payments.textOf('lastBodyRow').should.equal('No more payments.')
    await a11yAudit()
  })

  test('@getRowId, @initialState and @onStateChange', async function () {
    const changes: TableState<typeof defaultFeatures>[] = []
    const record = (state: TableState<typeof defaultFeatures>) => changes.push(state)
    await render(
      <template>
        <DataTable
          @data={{FIVE}}
          @name="payments"
          @getRowId={{byId}}
          @initialState={{hash sorting=(array (hash id="amount" desc=true))}}
          @onStateChange={{record}}
          as |t|
        >
          <t.SelectionColumn />
          <t.Column @id="amount" @label="Amount" @sortable={{true}} />
        </DataTable>
      </template>,
    )
    const payments = new DataTableHarness('payments')
    await payments
      .read('rowIds')
      .should.eql(['5kma53ae', 'derv1ws0', 'bhqecj4p', 'm5gr84i9', '3u1reuv4'])
    await payments.read('sortOf', 'amount').should.equal('descending')

    await payments.toggleRow(0)
    // the whole state
    await the(asPlain(changes.at(-1)?.rowSelection)).should.eql({ '5kma53ae': true })
    await the(asPlain(changes.at(-1)?.sorting)).should.eql([{ id: 'amount', desc: true }])

    await payments.sort('amount')
    await the(asPlain(changes.at(-1)?.sorting)).should.eql([{ id: 'amount', desc: false }])
    // the table keeps the state
    await payments.read('sortOf', 'amount').should.equal('ascending')
    await a11yAudit()
  })

  test('@state controls a slice: the table shows it, and tells @onStateChange', async function () {
    class State {
      @tracked sorting: SortingState = [{ id: 'email', desc: false }]
    }
    const state = new State()
    const setSorting = (next: TableState<typeof defaultFeatures>) => (state.sorting = next.sorting)
    await render(
      <template>
        <DataTable
          @data={{FIVE}}
          @name="payments"
          @state={{hash sorting=state.sorting}}
          @onStateChange={{setSorting}}
          as |t|
        >
          <t.Column @id="email" @label="Email" @sortable={{true}} />
        </DataTable>
      </template>,
    )
    const payments = new DataTableHarness('payments')
    await payments.read('sortOf', 'email').should.equal('ascending')
    await the(payments.column('email')[0]).should.equal('Abe45@example.com')

    await payments.sort('email')
    await the(state.sorting).should.eql([{ id: 'email', desc: true }])
    await payments.read('sortOf', 'email').should.equal('descending')

    state.sorting = []
    await rerender()
    // the table shows the state it is given
    await payments.read('sortOf', 'email').should.equal('none')
    await the(payments.column('email')[0]).should.equal('ken99@example.com')
    await a11yAudit()
  })

  test('@features: the table has only those features, and warns for a column argument that needs another', async function () {
    // Glint refuses a filter name that the features do not have, so this cast is the mistake.
    const includesString = 'includesString' as never
    const sortingOnly = tableFeatures({
      rowSortingFeature,
      sortedRowModel: createSortedRowModel(),
      sortFns: { alphanumeric: sortFn_alphanumeric, text: sortFn_text },
    })
    const warnings = await warningsOf(() =>
      render(
        <template>
          <DataTable @data={{TWELVE}} @features={{sortingOnly}} @name="payments" as |t|>
            <t.Column @id="email" @label="Email" @sortable={{true}} @hideable={{true}} />
            <t.Column @id="amount" @label="Amount" @filter={{includesString}} />
          </DataTable>
        </template>,
      ),
    )
    const payments = new DataTableHarness('payments')
    // no pagination
    await payments.read('rowCount').should.equal(12)
    await payments.sort('email')
    // sorting works
    await payments.read('sortOf', 'email').should.equal('ascending')
    await the(warnings).should.eql([
      'Joinery data table "payments": the column "email" has @hideable, but @features does not have columnVisibilityFeature. Add columnVisibilityFeature to @features, or remove @hideable.',
      'Joinery data table "payments": the column "amount" has @filter, but @features does not have columnFilteringFeature. Add columnFilteringFeature to @features, or remove @filter.',
    ])
    await a11yAudit()
  })

  test('a selection column with no rowSelectionFeature warns', async function () {
    const sortingOnly = tableFeatures({ rowSortingFeature })
    const warnings = await warningsOf(() =>
      render(
        <template>
          <DataTable @data={{FIVE}} @features={{sortingOnly}} as |t|>
            <t.Column @id="email" @label="Email" />
            <t.SelectionColumn />
          </DataTable>
        </template>,
      ),
    )
    await the(warnings).should.eql([
      'Joinery data table: <t.SelectionColumn> needs rowSelectionFeature, but @features does not have it. Add rowSelectionFeature to @features.',
    ])
  })

  test('the template form makes the column defs that createColumnHelper makes from the same options', async function () {
    const helper = createColumnHelper<typeof defaultFeatures, Payment>()
    const initial = (payment: Payment) => payment.email.charAt(0)
    const expected = [
      helper.accessor('status', { header: 'Status' }),
      helper.accessor('customer.name', { id: 'customer', header: 'Customer' }),
      helper.accessor(initial, { id: 'initial', header: 'Initial' }),
      helper.accessor('email', {
        header: 'Email',
        enableSorting: true,
        enableHiding: false,
        filterFn: 'includesString',
      }),
      helper.accessor('amount', { header: 'Amount', enableSorting: false }),
      helper.display({ id: 'select', header: 'Select', enableSorting: false, enableHiding: false }),
    ]
    let made: ColumnDef<typeof defaultFeatures, Payment>[] = []
    const keep = (table: Table<typeof defaultFeatures, Payment>) => {
      made = table.options.columns as ColumnDef<typeof defaultFeatures, Payment>[]
      return ''
    }
    await render(
      <template>
        <DataTable @data={{FIVE}} @name="payments">
          <:columns as |t|>
            <t.Column @id="status" @label="Status" />
            <t.Column @id="customer" @field="customer.name" @label="Customer" />
            <t.Column @id="initial" @label="Initial" @value={{initial}} />
            <t.Column
              @id="email"
              @label="Email"
              @sortable={{true}}
              @hideable={{false}}
              @filter="includesString"
            />
            <t.Column @id="amount" @label="Amount" @sortable={{false}} />
            <t.SelectionColumn />
          </:columns>
          <:footer as |dt|>{{keep dt.table}}</:footer>
        </DataTable>
      </template>,
    )
    // createColumnHelper leaves out the id of an accessor column whose id is its key.
    const plain = (def: object) => {
      const entries = Object.entries(def).filter(([key]) => key !== 'cell' && key !== 'meta')
      const options = Object.fromEntries(entries) as Record<string, unknown>
      return { id: options['accessorKey'], ...options }
    }
    await the(made.length).should.equal(expected.length)
    for (const [index, def] of expected.entries()) {
      // each column, by its index and id
      await the(plain(made[index]!)).should.eql(plain(def))
    }
    await a11yAudit()
  })

  test('Glint types a cell block by the row type of @data', async function () {
    await render(
      <template>
        <DataTable @data={{FIVE}} @name="payments" as |t|>
          <t.Column @id="email" @label="Email">
            <:cell as |c|>
              {{c.row.email}}
              {{! @glint-expect-error: a Payment has no "emial" }}
              {{c.row.emial}}
            </:cell>
          </t.Column>
          {{! @glint-expect-error: a Payment has no field "emial" }}
          <t.Column @id="typo" @field="emial" @label="Typo" />
        </DataTable>
      </template>,
    )
    await the(new DataTableHarness('payments').column('email')[0]).should.equal('ken99@example.com')
    await a11yAudit()
  })

  test("upstream's sort header, as a <:header> block in a sortable column, keeps upstream's DOM", async function () {
    await render(
      <template>
        <DataTable @data={{FIVE}} @name="payments" as |t|>
          <t.Column @id="email" @label="Email" @sortable={{true}} />
        </DataTable>
        <div id="upstream">
          <Button @name="upstream" @variant="ghost">
            Email
            <Icon @icon={{ArrowUpDown}} />
          </Button>
        </div>
      </template>,
    )
    const made = new DataTableHarness('payments').sortButton('email')
    const upstream = new ButtonHarness('upstream').element
    await the(made.className).should.equal(upstream.className)
    await the(made.textContent?.trim()).should.equal(upstream.textContent?.trim())
    await a11yAudit()
  })
})
