import Component from '@glimmer/component'
import { cached } from '@glimmer/tracking'
import { isDestroying } from '@ember/destroyable'
import { isDevelopingApp, macroCondition } from '@embroider/macros'
import type { TOC } from '@ember/component/template-only'
import { htmlSafe, type SafeString } from '@ember/template'
import { isUndefined } from '@sindresorhus/is'
import JoineryTable from '@ember-joinery/ember/components/table'
import { LatticeGrid, type GridTable } from '@ember-lattice/ember'
import { As, type TagName } from '@ember-joinery/primitives/as'
import type { CheckedState } from '@ember-joinery/primitives/checkbox'
import { translate } from '@ember-joinery/primitives/i18n'
import { idFor } from '@ember-joinery/primitives/id'
import type { PartModifier } from '@ember-joinery/primitives/part'
import { PartRegistry } from '@ember-joinery/primitives/part-registry'
import {
  functionalUpdate,
  type Cell,
  type Column,
  type ColumnDef,
  type Header,
  type Row,
  type RowData,
  type Table,
  type TableFeatures,
  type TableOptions,
  type TableState,
  type Updater,
} from '@ember-lattice/core'
import FlexRender from './flex-render.gts'
import { createTable, type EmberTable } from '../table.ts'
import { defaultFeatures, type DefaultFeatures } from '../default-features.ts'
import { messages } from '../messages.ts'
import { drawable } from '../-private/text.ts'
import {
  Declaration,
  HeadColumn,
  HeadSelection,
  InertColumn,
  RowColumn,
  RowSelection,
  type Renderer,
} from '../-private/declarations.gts'
import {
  filter,
  head,
  nextPage,
  previousPage,
  row,
  viewOptions,
  type DataTableHeader,
  type DataTableRow,
} from '../-private/parts.ts'
import {
  changeOption,
  checkDeclarations,
  columnDefOf,
  stateSlices,
  titleOf,
} from '../-private/template-form.ts'
import type {
  DataTableCellContext,
  DataTableColumnComponent,
  DataTableHeaderContext,
  DataTableSelectionColumnComponent,
} from '../-private/types.ts'

export type {
  DataTableAlign,
  DataTableCellContext,
  DataTableColumnArgs,
  DataTableColumnComponent,
  DataTableColumnSignature,
  DataTableHeaderContext,
  DataTableSelectionColumnArgs,
  DataTableSelectionColumnComponent,
  DataTableSelectionColumnSignature,
} from '../-private/types.ts'

export { ariaSort, type DataTableHeader, type DataTableRow } from '../-private/parts.ts'

/**
 * What a `<DataTable>` yields: its table, `FlexRender`, a modifier for each part, and, with
 * `@data`, the declarations of the columns.
 */
export interface DataTableParts<TFeatures extends TableFeatures, TData extends RowData> {
  /** The table: the one it was given (`@table`), or the one it makes from `@data`. */
  table: Table<TFeatures, TData>
  /** Renders a header, cell or footer from its column definition. */
  FlexRender: typeof FlexRender
  /**
   * Declares one column, with `@data`: `<t.Column @id="email" @label="Email" />`. It renders
   * nothing where it is: the table renders the column. Its `<:cell>` and `<:header>` blocks
   * give the content of its cells and of its header.
   */
  Column: DataTableColumnComponent<TFeatures, TData>
  /** Declares the selection column, with `@data`: a checkbox in the header and in each row. */
  SelectionColumn: DataTableSelectionColumnComponent
  /** On each header cell (`<t.Head {{dt.head header}}>`): its `aria-sort` and `colspan`. */
  head: PartModifier<HTMLTableCellElement, Record<string, never>, [DataTableHeader]>
  /** On each body row (`<t.Row {{dt.row row}}>`). */
  row: PartModifier<HTMLElement, Record<string, never>, [DataTableRow]>
  /** On a column's filter input (`<Input {{dt.filter "email"}}>`). */
  filter: PartModifier<HTMLElement, Record<string, never>, [string?]>
  /** On the button that goes back a page. */
  previousPage: PartModifier<HTMLElement>
  /** On the button that goes on a page. */
  nextPage: PartModifier<HTMLElement>
  /** On the dropdown menu that shows and hides columns (`<DropdownMenu {{dt.viewOptions}}>`). */
  viewOptions: PartModifier<HTMLElement>
}

export interface DataTableSignature<
  TFeatures extends TableFeatures = DefaultFeatures,
  TData extends RowData = RowData,
> {
  Args: {
    /**
     * The table, from `createTable()`: the upstream shape. You write the table in the block.
     * Give `@table` or `@data`, not both.
     */
    table?: Table<TFeatures, TData>
    /**
     * The rows: the template form. The data table makes its table from the columns that its
     * block declares (`<t.Column>`), and renders it. Give `@data` or `@table`, not both.
     */
    data?: readonly TData[]
    /** With `@data`: the id of a row, for its selection and the harness. Default its index. */
    getRowId?: (row: TData, index: number, parent?: Row<TFeatures, TData>) => string
    /** With `@data`: where the state starts, as table-core's `initialState`. Read once. */
    initialState?: Partial<TableState<TFeatures>>
    /**
     * With `@data`: the state slices that you control, as table-core's `state`
     * (`(hash sorting=this.sorting)`). The table shows them, and tells `@onStateChange`.
     */
    state?: Partial<TableState<TFeatures>>
    /** With `@data`: called with the whole state of the table after each change. */
    onStateChange?: (state: TableState<TFeatures>) => void
    /**
     * With `@data`: the table's features, from `tableFeatures()`. Default `defaultFeatures`:
     * sorting, filtering, pagination, visibility and selection. Read once.
     */
    features?: TFeatures
    /**
     * With `@data`: the classes of an element around the table, such as upstream's
     * `overflow-hidden rounded-md border`. Without it, no element is around the table.
     */
    tableClass?: string
    /** Its name, for its harness (`data-test-jn-name`) and its development messages. */
    name?: string
    /** The tag to render. Default `div`. */
    as?: TagName
    /**
     * Without a block: the accessible name of the `LatticeGrid` it renders the table in. The
     * grid needs `@ember-lattice/theme/lattice.css` and a parent with a height.
     */
    label?: string
    /** Without a block: the grid's row height in px. Default: the theme's `--lt-row-height`. */
    rowHeight?: number
  }
  Blocks: {
    /**
     * With `@table`: what goes around the table (a filter, the column menu, pagination) and the
     * table. Without a block, it renders the table in a `LatticeGrid`. With `@data`: the
     * declarations of the columns, and nothing else.
     */
    default: [DataTableParts<TFeatures, TData>]
    /** With `@data` and other named blocks: the declarations of the columns. */
    columns: [DataTableParts<TFeatures, TData>]
    /** With `@data`: what goes before the table, such as a filter and the column menu. */
    toolbar: [DataTableParts<TFeatures, TData>]
    /** With `@data`: what goes after the table, such as the pagination. */
    footer: [DataTableParts<TFeatures, TData>]
    /** With `@data`: what the body shows when it has no rows. Default `No results.` */
    empty: [DataTableParts<TFeatures, TData>]
    /** With `@data`: a last row of the body, over all columns, such as a sentinel that loads more. */
    bodyEnd: [DataTableParts<TFeatures, TData>]
  }
  Element: HTMLElement
}

/** An element around the table with the classes of `@tableClass`, or no element without them. */
const Around: TOC<{ Args: { class?: string }; Blocks: { default: [] } }> = <template>
  {{~#if @class~}}
    <div class={{@class}}>{{yield}}</div>
  {{~else~}}
    {{yield}}
  {{~/if~}}
</template>

type AnyTable = Record<string, any>

interface OwnedTableSignature {
  Args: {
    /** The data table that makes the table. */
    dt: DataTable<any, any>
  }
  Blocks: {
    /** The declarations of the columns, once for each mode. */
    columns: [DataTableParts<any, any>]
    toolbar: []
    /** What the body shows when it has no rows. */
    empty: []
    /** The last row of the body, if there is one. */
    bodyEnd: []
  }
}

/** The template form: the declarations, then the table with a cell of each one in each row. */
const OwnedTable: TOC<OwnedTableSignature> = <template>
  {{~! The declarations register first, outside the page. Nothing above reads them. ~}}
  {{~#if @dt.scratch~}}
    {{~#in-element @dt.scratch insertBefore=null~}}
      {{~yield
        (@dt.parts
          (component Declaration registry=@dt.registry)
          (component Declaration registry=@dt.registry kind="selection")
        )
        to="columns"
      ~}}
    {{~/in-element~}}
  {{~/if~}}
  {{yield to="toolbar"}}
  <Around @class={{@dt.args.tableClass}}>
    <JoineryTable as |tp|>
      <tp.Header>
        <tp.Row>
          {{~yield
            (@dt.parts (component HeadColumn dt=@dt tp=tp) (component HeadSelection dt=@dt tp=tp))
            to="columns"
          ~}}
        </tp.Row>
      </tp.Header>
      <tp.Body>
        {{~#each @dt.rows key="id" as |r|~}}
          <tp.Row data-state={{if (@dt.isRowSelected r) "selected"}} {{row r}}>
            {{~yield
              (@dt.parts
                (component RowColumn dt=@dt tp=tp row=r) (component RowSelection dt=@dt tp=tp row=r)
              )
              to="columns"
            ~}}
          </tp.Row>
        {{~else~}}
          <tp.Row>
            <tp.Cell colspan={{@dt.columnCount}} class="jn-data-table-empty">
              {{~yield to="empty"~}}
            </tp.Cell>
          </tp.Row>
        {{~/each~}}
        {{~yield to="bodyEnd"~}}
      </tp.Body>
    </JoineryTable>
  </Around>
</template>

/**
 * A data table, in one of two forms.
 *
 * The template form: give the rows as `@data`, and declare the columns in the block. The data
 * table makes its TanStack table from the declarations, and renders it with Joinery's Table.
 * A column with no `<:cell>` block shows the text of its value, or of `@format`. A `@sortable`
 * column has a sort button in its header, and its header cell has `aria-sort`:
 *
 *   <DataTable @data={{payments}} @name="payments" as |t|>
 *     <t.SelectionColumn />
 *     <t.Column @id="status" @label="Status">
 *       <:cell as |c|><Badge @variant="outline">{{c.value}}</Badge></:cell>
 *     </t.Column>
 *     <t.Column @id="email" @label="Email" @sortable={{true}} />
 *     <t.Column @id="amount" @label="Amount" @format={{usd}} @align="end" />
 *   </DataTable>
 *
 * Put only declarations in that block: the table renders it again in the header row and in each
 * body row, where each declaration renders its own cell. The columns are in template order. With
 * `<:toolbar>`, `<:footer>`, `<:empty>` or `<:bodyEnd>`, put the declarations in `<:columns>`.
 *
 * The upstream shape: give the table from `createTable()` as `@table`, and write the table in
 * the block, as upstream's guide does. The data table renders only the element around it,
 * upstream's `<div className="w-full">`, which `DataTableHarness` scopes to:
 *
 *   <DataTable @table={{this.table}} class="w-full" as |dt|>
 *     <Input placeholder="Filter emails..." {{dt.filter "email"}} … />
 *     <Table as |t|>
 *       …<t.Head {{dt.head header}}><dt.FlexRender @header={{header}} /></t.Head>
 *       …<t.Row {{dt.row row}}>…</t.Row>
 *     </Table>
 *     <Button {{dt.previousPage}} …>Previous</Button>
 *     <Button {{dt.nextPage}} …>Next</Button>
 *   </DataTable>
 *
 * In both forms, it yields the modifiers that mark each part for the harness, and that give the
 * header cells their `aria-sort`, which upstream's leave out.
 *
 * With `@table` and no block, it renders the table in Lattice's virtual grid, `LatticeGrid`, with
 * the APG grid keyboard: `<DataTable @table={{this.table}} @label="Payments" />`.
 */
export default class DataTable<
  TFeatures extends TableFeatures = DefaultFeatures,
  TData extends RowData = RowData,
>
  extends Component<DataTableSignature<TFeatures, TData>>
  implements Renderer
{
  /** The declarations of the columns, with `@data`. */
  readonly registry = new PartRegistry<Declaration>()
  #owned: EmberTable<TFeatures, TData> | undefined
  /**
   * An element outside the page, where the declarations render their markers. A server render
   * (FastBoot) has no `document`, so there the template form has no columns: give `@table`.
   */
  readonly scratch: HTMLElement | undefined = isUndefined(globalThis.document)
    ? undefined
    : globalThis.document.createElement('div')
  #options: TableOptions<TFeatures, TData> | undefined

  get id(): string {
    return idFor(this)
  }

  /** The table, as the grid reads it: the same table-core table, from the same engine. */
  get grid(): GridTable {
    return this.table as unknown as GridTable
  }

  /** The accessible name of the grid, which a `DataTable` with no block needs. */
  get label(): string {
    const { label } = this.args
    if (!label) throw new Error('Joinery data table: give a @label to a <DataTable> with no block')
    return label
  }

  /** Whether it makes and renders a table of its own: it has `@data`. */
  get ownsTable(): boolean {
    const { table, data } = this.args
    if (macroCondition(isDevelopingApp())) {
      if (table !== undefined && data !== undefined) {
        throw new Error(
          `${titleOf(this.args.name)}: give @table or @data, not both. With @table, you write the table in the block. With @data, the data table makes the table from the columns that its block declares.`,
        )
      }
    }
    return table === undefined && data !== undefined
  }

  get features(): TFeatures {
    return (this.args.features ?? defaultFeatures) as unknown as TFeatures
  }

  /**
   * The declarations, in template order: the order of their markers. Read it only after the
   * columns block, which registers them.
   */
  @cached
  get declarations(): readonly Declaration[] {
    const items = this.registry.items
    const order = new Map<string, number>()
    this.scratch?.querySelectorAll('[data-jn-column]').forEach((marker, index) => {
      order.set(marker.getAttribute('data-jn-column')!, index)
    })
    const declarations = items
      .filter(item => order.has(item.key))
      .sort((a, b) => order.get(a.key)! - order.get(b.key)!)
    if (macroCondition(isDevelopingApp())) {
      checkDeclarations(this, this.features, declarations, this.args.name)
    }
    return declarations
  }

  /** The column defs that the declarations make, in template order. */
  @cached
  get columnDefs(): ColumnDef<TFeatures, TData>[] {
    return this.declarations.map(declaration => columnDefOf<TFeatures, TData>(declaration))
  }

  /** The state slices of the features, each with its `on<Slice>Change`. */
  @cached
  get slices(): string[] {
    return stateSlices(this.features)
  }

  /** The table: `@table`, or the one it makes from `@data`. */
  get table(): Table<TFeatures, TData> {
    return this.args.table ?? this.ownedTable()
  }

  /** The table it makes from `@data`, made the first time it is read: after the columns block. */
  ownedTable(): EmberTable<TFeatures, TData> {
    return (this.#owned ??= createTable(() => this.options()))
  }

  /**
   * The options of the table it makes. After the data table is destroyed, the last ones:
   * table-core can read them in a microtask, and its declarations have gone.
   */
  options(): TableOptions<TFeatures, TData> {
    if (isDestroying(this) && this.#options) return this.#options
    const { data, getRowId, initialState, state, onStateChange } = this.args
    const options: Record<string, unknown> = {
      features: this.features,
      data: data ?? [],
      columns: this.columnDefs,
    }
    if (getRowId) options['getRowId'] = getRowId
    if (initialState) options['initialState'] = initialState
    if (state) options['state'] = state
    if (state || onStateChange) {
      for (const slice of this.slices) {
        options[changeOption(slice)] = (updater: Updater<unknown>) => this.change(slice, updater)
      }
    }
    return (this.#options = options as unknown as TableOptions<TFeatures, TData>)
  }

  /**
   * A change to a slice of the state: the table keeps it, unless `@state` controls the slice,
   * and `@onStateChange` gets the whole new state.
   */
  change(slice: string, updater: Updater<unknown>): void {
    const table = this.ownedTable() as unknown as AnyTable
    const current = table['state'] as Record<string, unknown>
    const next = functionalUpdate(updater, current[slice])
    const controlled = this.args.state !== undefined && slice in this.args.state
    if (!controlled) (table['options'].atoms?.[slice] ?? table['baseAtoms'][slice])?.set(next)
    this.args.onStateChange?.({ ...current, [slice]: next } as TableState<TFeatures>)
  }

  /** What a block gets: the table, the modifiers and the declarations of one mode. */
  parts = (
    Column: unknown,
    SelectionColumn: unknown = InertColumn,
  ): DataTableParts<TFeatures, TData> => {
    const tableOf = () => this.table
    return {
      Column,
      SelectionColumn,
      get table() {
        return tableOf()
      },
      FlexRender,
      head,
      row,
      filter,
      previousPage,
      nextPage,
      viewOptions,
    } as unknown as DataTableParts<TFeatures, TData>
  }

  /** What the blocks other than the columns get: the table and the modifiers. */
  get inertParts(): DataTableParts<TFeatures, TData> {
    return this.parts(InertColumn)
  }

  /** How many columns it shows. */
  get columnCount(): number {
    const table = this.table as unknown as AnyTable
    return (table['getVisibleLeafColumns'] ?? table['getAllLeafColumns'])().length
  }

  headerOf = (id: string | undefined): Header<TFeatures, TData> | undefined =>
    this.table.getLeafHeaders().find(header => header.column.id === id)

  cellOf = (tableRow: Row<TFeatures, TData>, id: string | undefined) => {
    const cell = id === undefined ? undefined : tableRow.getAllCellsByColumnId()[id]
    return (cell?.column as AnyTable | undefined)?.['getIsVisible']?.() === false ? undefined : cell
  }

  widthOf = (size: number | undefined): SafeString | undefined =>
    Number.isFinite(size) ? htmlSafe(`width: ${size}px`) : undefined

  get rows(): Row<TFeatures, TData>[] {
    return this.table.getRowModel().rows
  }

  cellContext = (cell: Cell<TFeatures, TData>): DataTableCellContext<TFeatures, TData> => ({
    value: cell.getValue(),
    row: cell.row.original,
    column: cell.column,
    table: this.table,
    cell,
  })

  headerContext = (
    header: Header<TFeatures, TData>,
    label: string | undefined,
  ): DataTableHeaderContext<TFeatures, TData> => ({
    label: label ?? '',
    column: header.column,
    header,
    table: this.table,
  })

  /** The text of a cell with no block: its value, or what `@format` makes of it. */
  text = (
    cell: Cell<TFeatures, TData>,
    format: ((value: any, row: TData) => unknown) | undefined,
  ) => {
    const value = cell.getValue()
    return drawable(format ? format(value, cell.row.original) : value)
  }

  /** The sort of a header's button, as upstream's: ascending, then descending, then again. */
  toggleSorting = (column: Column<TFeatures, TData>): void => {
    const each = column as unknown as AnyTable
    each['toggleSorting'](each['getIsSorted']() === 'asc')
  }

  /** The state of the header's checkbox: every row of the page, some of them, or none. */
  get pageSelection(): CheckedState {
    const table = this.table as unknown as AnyTable
    return (
      table['getIsAllPageRowsSelected']?.() ||
      (table['getIsSomePageRowsSelected']?.() && 'indeterminate')
    )
  }

  toggleAllPageRows = (value: CheckedState): void => {
    ;(this.table as unknown as AnyTable)['toggleAllPageRowsSelected']?.(Boolean(value))
  }

  isRowSelected = (tableRow: Row<TFeatures, TData>): boolean =>
    Boolean((tableRow as unknown as AnyTable)['getIsSelected']?.())

  toggleRow = (tableRow: Row<TFeatures, TData>, value: CheckedState): void => {
    ;(tableRow as unknown as AnyTable)['toggleSelected']?.(Boolean(value))
  }

  selectAllLabel = (label: string | undefined): string =>
    label ?? translate(this, messages.selectAll)

  selectRowLabel = (label: string | undefined): string =>
    label ?? translate(this, messages.selectRow)

  get noResults(): string {
    return translate(this, messages.noResults)
  }

  <template>
    <As
      @as={{@as}}
      @tag="div"
      id={{this.id}}
      data-test-jn="data-table"
      data-test-jn-name={{@name}}
      ...attributes
    >
      {{~#if this.ownsTable~}}
        <OwnedTable @dt={{this}}>
          <:columns as |t|>
            {{~#if (has-block "columns")~}}
              {{yield t to="columns"}}
            {{~else~}}
              {{yield t}}
            {{~/if~}}
          </:columns>
          <:toolbar>
            {{~yield this.inertParts to="toolbar"~}}
          </:toolbar>
          <:empty>
            {{~#if (has-block "empty")~}}
              {{yield this.inertParts to="empty"}}
            {{~else~}}
              {{this.noResults}}
            {{~/if~}}
          </:empty>
          <:bodyEnd>
            {{~#if (has-block "bodyEnd")~}}
              <tr class="jn-data-table-body-end" data-slot="data-table-body-end">
                <td colspan={{this.columnCount}}>
                  {{~yield this.inertParts to="bodyEnd"~}}
                </td>
              </tr>
            {{~/if~}}
          </:bodyEnd>
        </OwnedTable>
        {{yield this.inertParts to="footer"}}
      {{~else if (has-block)~}}
        {{yield this.inertParts}}
      {{~else~}}
        <LatticeGrid @table={{this.grid}} @label={{this.label}} @rowHeight={{@rowHeight}} />
      {{~/if~}}
    </As>
  </template>
}
