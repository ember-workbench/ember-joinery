import { DropdownMenuHarness } from '@ember-joinery/test-support'

/** The styled dropdown menu, with the elements in its content and items that the tests read. */
export class Menu extends DropdownMenuHarness {
  /** The first element with `data-slot="<slot>"` in the content. */
  slot(slot: string): HTMLElement | null {
    return this.content?.querySelector<HTMLElement>(`[data-slot="${slot}"]`) ?? null
  }

  /** The first element in the item `label` that matches `selector`. */
  #inItem(label: string, selector: string): HTMLElement | null {
    return this.item(label).querySelector<HTMLElement>(selector)
  }

  /** The first icon (`svg`) in the item `label`. */
  iconOf(label: string): HTMLElement | null {
    return this.#inItem(label, 'svg')
  }

  /** The shortcut of the item `label`, by its `data-slot`. */
  shortcutOf(label: string): HTMLElement | null {
    return this.#inItem(label, '[data-slot="dropdown-menu-shortcut"]')
  }

  /** The shortcut of the item `label`, by its `shortcut` part. */
  shortcutPartOf(label: string): HTMLElement | null {
    return this.#inItem(label, '[data-test-jn-part="shortcut"]')
  }

  /** The indicator of the checkbox item `label`. */
  checkboxIndicatorOf(label: string): HTMLElement | null {
    return this.#inItem(label, '[data-slot="dropdown-menu-checkbox-item-indicator"]')
  }

  /** The Lucide check mark in the item `label`. */
  checkMarkOf(label: string): HTMLElement | null {
    return this.#inItem(label, 'svg.lucide')
  }

  /** The mark (`svg`) in the indicator of the radio item `label`. */
  radioMarkOf(label: string): HTMLElement | null {
    return this.#inItem(label, '[data-slot="dropdown-menu-radio-item-indicator"] svg')
  }

  /** The chevron (`svg.jn-rtl-flip`) of the submenu trigger `label`. */
  chevronOf(label: string): HTMLElement | null {
    return this.#inItem(label, 'svg.jn-rtl-flip')
  }
}
