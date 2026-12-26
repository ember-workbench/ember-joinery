// Joinery's own example, not upstream's: the same table in Lattice's virtual grid.
import Component from '@glimmer/component'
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

const features = tableFeatures({
  columnSizingFeature,
  rowSelectionFeature,
  rowSortingFeature,
  sortedRowModel: createSortedRowModel(),
  sortFns: { alphanumeric: sortFn_alphanumeric, basic: sortFn_basic },
})

const usd = new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD' })

// The grid shows a column's value as text: `meta.lattice.format` (or a `meta.lattice.cell`
// component) takes the place of the column's `cell`.
const columns: ColumnDef<typeof features, Payment>[] = [
  selectionColumn() as ColumnDef<typeof features, Payment>,
  { id: 'status', accessorKey: 'status', header: 'Status', size: 120, enableSorting: false },
  { id: 'email', accessorKey: 'email', header: 'Email', size: 240, sortFn: 'alphanumeric' },
  {
    id: 'amount',
    accessorKey: 'amount',
    header: 'Amount',
    size: 120,
    sortFn: 'basic',
    meta: { lattice: { format: value => usd.format(value as number), align: 'end' } },
  },
]

const data: Payment[] = [
  { id: 'm5gr84i9', amount: 316, status: 'success', email: 'ken99@example.com' },
  { id: '3u1reuv4', amount: 242, status: 'success', email: 'Abe45@example.com' },
  { id: 'derv1ws0', amount: 837, status: 'processing', email: 'Monserrat44@example.com' },
  { id: '5kma53ae', amount: 874, status: 'success', email: 'Silas22@example.com' },
  { id: 'bhqecj4p', amount: 721, status: 'failed', email: 'carmella@example.com' },
]

export type Payment = {
  id: string
  amount: number
  status: 'pending' | 'processing' | 'success' | 'failed'
  email: string
}

export default class DataTableGrid extends Component {
  table = createTable(() => ({ features, columns, data, getRowId: (row: Payment) => row.id }))

  <template>
    <div class="h-64 w-full">
      <DataTable @table={{this.table}} @name="payments" @label="Payments" />
    </div>
  </template>
}
