/*
 * The modifiers that a data table yields, and that its template form puts on the parts it
 * renders: each marks its part for `DataTableHarness`, and `head` gives a header cell its
 * `aria-sort` and `colspan`.
 */
import { part } from '@ember-joinery/primitives/part'

/** What `dt.head` reads of a header, whatever its table's features. */
export interface DataTableHeader {
  isPlaceholder: boolean
  colSpan: number
  column: {
    id: string
    /** From the sorting feature: `asc`, `desc`, or `false`. */
    getIsSorted?: () => false | 'asc' | 'desc'
    /** From the sorting feature: the column's place among the sorts. */
    getSortIndex?: () => number
  }
}

/** What `dt.row` reads of a row. */
export interface DataTableRow {
  id: string
}

/** The parts' `data-test-jn-owner`: the data table around them, by the `id` it has. */
function ownedByDataTable(element: Element): void {
  const root = element.parentElement?.closest('[data-test-jn="data-table"]')
  if (root?.id) element.setAttribute('data-test-jn-owner', root.id)
}

/** What the column's sort is, as `aria-sort` says it: only the first sort, as ARIA asks. */
export function ariaSort(header: DataTableHeader): 'ascending' | 'descending' | undefined {
  if (header.isPlaceholder) return undefined
  const column = header.column
  const sorted = column.getIsSorted?.()
  if (!sorted) return undefined
  if ((column.getSortIndex?.() ?? 0) > 0) return undefined
  return sorted === 'asc' ? 'ascending' : 'descending'
}

const marker = (name: string, value?: string) => ({
  'data-test-jn-part': name,
  'data-test-jn-value': value,
})

/**
 * `<t.Head {{dt.head header}}>`: a header cell's sort, in `aria-sort` (`ascending` or
 * `descending` on the column the rows are sorted by, as the APG's sortable table has it), its
 * `colspan` over grouped columns, and the column's id for the harness.
 */
export const head = part<HTMLTableCellElement, Record<string, never>, [DataTableHeader]>(
  (_, [header]) => ({
    attributes: {
      'aria-sort': ariaSort(header),
      colspan: header.colSpan > 1 ? header.colSpan : undefined,
      ...marker('head', header.column.id),
    },
    element: ownedByDataTable,
  }),
)

/** `<t.Row {{dt.row row}}>`: a body row, with its row's id, for the harness. */
export const row = part<HTMLElement, Record<string, never>, [DataTableRow]>((_, [tableRow]) => ({
  attributes: marker('row', tableRow.id),
  element: ownedByDataTable,
}))

/** `<Input {{dt.filter "email"}}>`: the input that filters a column, by the column's id. */
export const filter = part<HTMLElement, Record<string, never>, [string?]>((_, [columnId]) => ({
  attributes: marker('filter', columnId),
  element: ownedByDataTable,
}))

/** `<Button {{dt.previousPage}}>`: the button that goes back a page. */
export const previousPage = part<HTMLElement>(() => ({
  attributes: marker('previous-page'),
  element: ownedByDataTable,
}))

/** `<Button {{dt.nextPage}}>`: the button that goes on a page. */
export const nextPage = part<HTMLElement>(() => ({
  attributes: marker('next-page'),
  element: ownedByDataTable,
}))

/** `<DropdownMenu {{dt.viewOptions}}>`: the menu of columns to show and hide. */
export const viewOptions = part<HTMLElement>(() => ({
  attributes: marker('view-options'),
  element: ownedByDataTable,
}))
