import type { ComponentLike } from '@glint/template'
import type {
  Cell,
  Column,
  DeepKeys,
  FilterFnOption,
  Header,
  RowData,
  Table,
  TableFeatures,
} from '@ember-lattice/core'

/** Where a column puts the content of its header and its cells. */
export type DataTableAlign = 'start' | 'center' | 'end'

/**
 * What a `<:cell as |c|>` block of a `<t.Column>` gets: the value of the cell, the row's data,
 * and table-core's column, table and cell.
 */
export interface DataTableCellContext<TFeatures extends TableFeatures, TData extends RowData> {
  /** The cell's value: the row's `@field`, or what `@value` reads from the row. */
  value: any
  /** The row's data: the item of `@data` that the row shows. */
  row: TData
  /** table-core's column. */
  column: Column<TFeatures, TData>
  /** table-core's table. */
  table: Table<TFeatures, TData>
  /** table-core's cell. Its `row` has the row's state: `c.cell.row.getIsSelected()`. */
  cell: Cell<TFeatures, TData>
}

/** What a `<:header as |h|>` block of a `<t.Column>` gets. */
export interface DataTableHeaderContext<TFeatures extends TableFeatures, TData extends RowData> {
  /** The column's `@label`. */
  label: string
  /** table-core's column: `h.column.getIsSorted()`. */
  column: Column<TFeatures, TData>
  /** table-core's header. */
  header: Header<TFeatures, TData>
  /** table-core's table. */
  table: Table<TFeatures, TData>
}

/** The arguments of a `<t.Column>`: one column of the table. */
export interface DataTableColumnArgs<TFeatures extends TableFeatures, TData extends RowData> {
  /** The column's id: the key of its sort, filter and visibility, and its name in the harness. */
  id: string
  /** The header's text. The column menu and the harness read it, so it is a string. */
  label: string
  /** The key of the value in each row (a path with dots, such as `user.name`). Default `@id`. */
  field?: DeepKeys<TData>
  /** A function that reads the value from a row, in place of `@field`. */
  value?: (row: TData, index: number) => unknown
  /** The column's width, in pixels. */
  size?: number
  /** Whether the user can sort by the column. The table puts a sort button in its header. */
  sortable?: boolean
  /** Whether the user can hide the column. Default `true`. */
  hideable?: boolean
  /** How a filter matches a value: a filter function, or the name of one in the features. */
  filter?: FilterFnOption<TFeatures, TData>
  /** Makes the text of a cell with no `<:cell>` block from its value. */
  format?: (value: any, row: TData) => unknown
  /** Where the header and each cell put their content: `start`, `center` or `end`. */
  align?: DataTableAlign
}

export interface DataTableColumnSignature<TFeatures extends TableFeatures, TData extends RowData> {
  Args: DataTableColumnArgs<TFeatures, TData>
  Blocks: {
    /** The content of each cell of the column, in the cell element that the table owns. */
    cell: [DataTableCellContext<TFeatures, TData>]
    /** The content of the header. A sortable column keeps its sort button around it. */
    header: [DataTableHeaderContext<TFeatures, TData>]
  }
}

/** The arguments of a `<t.SelectionColumn>`. */
export interface DataTableSelectionColumnArgs {
  /** The column's id. Default `select`. */
  id?: string
  /** The column's name, for the column menu. Default `Select`. */
  label?: string
  /** The name of the header's checkbox, which selects each row of the page. Default `Select all`. */
  selectAllLabel?: string
  /** The name of each row's checkbox. Default `Select row`. */
  selectRowLabel?: string
}

export interface DataTableSelectionColumnSignature {
  Args: DataTableSelectionColumnArgs
}

/** A `<t.Column>`, as a data table yields it. */
export type DataTableColumnComponent<
  TFeatures extends TableFeatures,
  TData extends RowData,
> = ComponentLike<DataTableColumnSignature<TFeatures, TData>>

/** A `<t.SelectionColumn>`, as a data table yields it. */
export type DataTableSelectionColumnComponent = ComponentLike<DataTableSelectionColumnSignature>
