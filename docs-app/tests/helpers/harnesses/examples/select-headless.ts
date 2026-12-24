import { SelectHarness } from '@ember-joinery/test-support'

/** The select, with the indicator of each option. */
export class HeadlessSelect extends SelectHarness {
  indicatorOf(value: string): HTMLElement | null {
    return this.option(value).querySelector('[data-test-jn-part="option-indicator"]')
  }
}
