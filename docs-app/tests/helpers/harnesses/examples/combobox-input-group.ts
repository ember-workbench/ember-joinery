import { ComboboxHarness } from '@ember-joinery/test-support'

/** The combobox, with the icon in its addon and the separators in its list. */
export class TimezoneCombobox extends ComboboxHarness {
  get addonIcon(): SVGSVGElement | null {
    return this.queryPart('addon')?.querySelector('svg') ?? null
  }

  /** The width of the list, as `offsetWidth` gives it, or 0 while it is closed. */
  get contentWidth(): number {
    return this.content?.offsetWidth ?? 0
  }

  get separator(): HTMLElement | null {
    return this.content?.querySelector('[data-slot="combobox-separator"]') ?? null
  }
}
