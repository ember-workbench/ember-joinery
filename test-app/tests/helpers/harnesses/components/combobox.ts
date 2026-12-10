import { ComboboxHarness } from '@ember-joinery/test-support'

/** The combobox, with the elements inside its parts that the tests read. */
export class Combo extends ComboboxHarness {
  /** The chevron icon in the trigger. */
  get triggerIcon(): Element | null {
    return this.trigger?.querySelector('[data-test-jn-part="trigger-icon"]') ?? null
  }

  /** The check mark box of the item with this label, or `null`. */
  indicatorOf(label: string): HTMLElement | null {
    return this.item(label).querySelector('.jn-combobox-item-indicator')
  }

  /** The `<svg>` in the check mark box of the item with this label, or `null`. */
  checkOf(label: string): SVGElement | null {
    return this.indicatorOf(label)?.querySelector('svg') ?? null
  }

  /** The remove button of the chip with this label. */
  chipRemove(label: string): HTMLElement {
    return this.chip(label).querySelector('[data-test-jn-part="chip-remove"]')!
  }

  /** The chevron button inside the input group, or `null`. */
  get groupButton(): Element | null {
    return this.part('input-group').querySelector('[data-slot="input-group-button"]')
  }
}
