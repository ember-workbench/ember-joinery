import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ember } from '@harnessed-ts/ember'
import { GridHarness } from '@ember-lattice/test-support'
import { selectionColumn } from '@ember-lattice/ember'
import {
  DataTable,
  columnSizingFeature,
  createSortedRowModel,
  createTable,
  rowSelectionFeature,
  rowSortingFeature,
  sortFn_alphanumeric,
  sortFn_basic,
  tableFeatures,
  type ColumnDef,
} from '@ember-joinery/data-table'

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

const features = tableFeatures({
  columnSizingFeature,
  rowSelectionFeature,
  rowSortingFeature,
  sortedRowModel: createSortedRowModel(),
  sortFns: { alphanumeric: sortFn_alphanumeric, basic: sortFn_basic },
})

const usd = new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD' })

/** The guide's columns, with the grid's options: `meta.lattice.format` in place of `cell`. */
const columns: ColumnDef<typeof features, Payment>[] = [
  selectionColumn() as ColumnDef<typeof features, Payment>,
  { id: 'status', accessorKey: 'status', header: 'Status', enableSorting: false },
  { id: 'email', accessorKey: 'email', header: 'Email', sortFn: 'alphanumeric' },
  {
    id: 'amount',
    accessorKey: 'amount',
    header: 'Amount',
    sortFn: 'basic',
    meta: { lattice: { format: value => usd.format(value as number), align: 'end' } },
  },
]

class Payments {
  @tracked data: Payment[] = FIVE
  table = createTable(() => ({
    features,
    columns,
    data: this.data,
    getRowId: (payment: Payment) => payment.id,
  }))
}

module('Integration | components | data-table | grid', function (hooks) {
  setupRenderingTest(hooks)

  test('without a block, it renders its table in a LatticeGrid', async function (assert) {
    const { table } = new Payments()
    await render(
      <template>
        <div style="height: 320px">
          <DataTable @table={{table}} @name="payments" @label="Payments" />
        </div>
      </template>,
    )
    assert
      .dom('[data-test-jn="data-table"][data-test-jn-name="payments"] [role="grid"]')
      .hasAttribute('aria-label', 'Payments', 'the grid, inside the data table, has its label')
    const grid = GridHarness.named(ember(), 'Payments')
    assert.strictEqual(await grid.rowCount(), 5)
    assert.deepEqual(await grid.columnIds(), ['__lattice_select', 'status', 'email', 'amount'])
    assert.strictEqual(await grid.cell(0, 'email').text(), 'ken99@example.com')
    assert.strictEqual(await grid.cell(0, 'amount').text(), '$316.00', 'meta.lattice.format')
    await a11yAudit()
  })

  test('the grid sorts and selects through the table, whose state follows', async function (assert) {
    const { table } = new Payments()
    await render(
      <template>
        <div style="height: 320px">
          <DataTable @table={{table}} @label="Payments" />
        </div>
      </template>,
    )
    const grid = GridHarness.named(ember(), 'Payments')
    await grid.header('Amount').toggleSort()
    // table-core sorts a column of numbers from the largest first.
    assert.strictEqual(await grid.header('Amount').sort(), 'descending')
    assert.deepEqual(table.state.sorting, [{ id: 'amount', desc: true }])
    assert.strictEqual(await grid.cell(0, 'amount').text(), '$874.00')

    await grid.toggleRowSelection(0)
    assert.true(await grid.cell(0, 'email').isSelected(), 'the row reads as selected')
    assert.deepEqual(
      table.getSelectedRowModel().rows.map(row => row.id),
      ['5kma53ae'],
    )
    await a11yAudit()
  })

  test('data the options function reads re-renders the grid when it changes', async function (assert) {
    const payments = new Payments()
    await render(
      <template>
        <div style="height: 320px">
          <DataTable @table={{payments.table}} @label="Payments" />
        </div>
      </template>,
    )
    const grid = GridHarness.named(ember(), 'Payments')
    assert.strictEqual(await grid.rowCount(), 5)
    payments.data = FIVE.slice(0, 2)
    await settled()
    assert.strictEqual(await grid.rowCount(), 2)
    assert.strictEqual(await grid.cell(1, 'email').text(), 'Abe45@example.com')
  })
})
