import { MenubarHarness } from '@ember-joinery/test-support'

/** A menubar, with the parts of its menus that its harness does not name. */
export class MenubarPartsHarness extends MenubarHarness {
  /** The first element inside `element` with the `data-slot` `slot`, or `null`. */
  slot(element: Element, slot: string): HTMLElement | null {
    return element.querySelector<HTMLElement>(`[data-slot="${slot}"]`)
  }

  /** The check of a checkbox item. */
  checkIndicatorOf(item: Element): HTMLElement | null {
    return item.querySelector<HTMLElement>('.jn-menubar-checkbox-item-indicator')
  }

  /** The dot icon of a radio item. */
  radioIconOf(item: Element): SVGElement | null {
    return item.querySelector<SVGElement>('.jn-menubar-radio-item-indicator svg')
  }

  /** The chevron of a sub-menu trigger, which turns in right-to-left text. */
  chevronOf(item: Element): SVGElement | null {
    return item.querySelector<SVGElement>('svg.jn-rtl-flip')
  }

  /** The first icon of an item. */
  iconOf(item: Element): SVGElement | null {
    return item.querySelector('svg')
  }
}
