import { RadioGroupHarness } from '@ember-joinery/test-support'

/** The radio group, with the indicator of each item. */
export class DrinkGroup extends RadioGroupHarness {
  /** The indicator inside the item for `value`, when it shows. */
  indicator(value: string): HTMLElement | null {
    return this.item(value).querySelector('[data-test-jn-part="indicator"]')
  }
}
