import { SheetHarness as BaseSheetHarness } from '@ember-joinery/test-support'

/** A sheet, with the header and the footer of its content. */
export class SheetHarness extends BaseSheetHarness {
  /** The header of the content (`data-slot="sheet-header"`), or `null`. */
  get header(): HTMLElement | null {
    return this.content?.querySelector<HTMLElement>('[data-slot="sheet-header"]') ?? null
  }

  /** The footer of the content (`data-slot="sheet-footer"`), or `null`. */
  get footer(): HTMLElement | null {
    return this.content?.querySelector<HTMLElement>('[data-slot="sheet-footer"]') ?? null
  }
}
