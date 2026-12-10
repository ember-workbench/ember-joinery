import { DataTableHarness, type DataTableColumn } from '@ember-joinery/data-table/test-support'

/** A data table, with the elements that its blocks render in a cell, a header or a row. */
export class Payments extends DataTableHarness {
  /** The badge that a `<:cell>` block renders in the status cell of row `index`. */
  badgeIn(index: number): HTMLElement | null {
    return this.cell(index, 'status').querySelector('[data-slot="badge"]')
  }

  /** How many badges the status cell of row `index` holds. */
  badgeCountIn(index: number): number {
    return this.cell(index, 'status').querySelectorAll('[data-slot="badge"]').length
  }

  /** The `span.lowercase` that a `<:cell>` block renders in the email cell of row `index`. */
  lowercaseEmailIn(index: number): HTMLElement | null {
    return this.cell(index, 'email').querySelector('span.lowercase')
  }

  /** The button in the header cell of `column`, or `null` when it has none. */
  headButton(column: DataTableColumn): HTMLButtonElement | null {
    return this.head(column).querySelector('button')
  }

  /** The button in the cell of `column` in row `index`, or `null`. */
  cellButton(index: number, column: DataTableColumn): HTMLButtonElement | null {
    return this.cell(index, column).querySelector('button')
  }

  /** The sort icon in the sort button of `column`, or `null`. */
  sortIcon(column: DataTableColumn): SVGSVGElement | null {
    return this.sortButton(column).querySelector('svg')
  }

  /** What a `<:header>` block renders with the column's label in `data-label`, in its sort button. */
  headerBlockIn(column: DataTableColumn, label: string): HTMLElement | null {
    return this.sortButton(column).querySelector(`span[data-label="${label}"]`)
  }

  /** The `span.sr-only` that a `<:header>` block renders in the header cell of `column`. */
  srOnlyLabelIn(column: DataTableColumn): HTMLElement | null {
    return this.head(column).querySelector('span.sr-only')
  }

  /** The element that `@tableClass="rounded-md border"` puts around the table, or `null`. */
  get tableFrame(): Element | null {
    return this.table.table.closest('.rounded-md.border')
  }

  /** The first cell of the body: the `<:empty>` cell when no row matches. */
  get firstBodyCell(): HTMLTableCellElement | null {
    return this.table.table.tBodies[0]?.querySelector('td') ?? null
  }

  /** The last row of the body: the `<:bodyEnd>` row, when there is one. */
  get lastBodyRow(): Element | null {
    return this.table.table.tBodies[0]?.lastElementChild ?? null
  }

  /** The cell of the last row of the body. */
  get lastBodyCell(): HTMLTableCellElement | null {
    return this.lastBodyRow?.querySelector('td') ?? null
  }

  /** The `[data-sentinel]` element in the last row of the body. */
  get sentinel(): HTMLElement | null {
    return this.lastBodyRow?.querySelector('[data-sentinel]') ?? null
  }
}
