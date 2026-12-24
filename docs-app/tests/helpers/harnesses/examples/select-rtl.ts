import { SelectHarness } from '@ember-joinery/test-support'

/** A select, with the check mark of each option. */
export class Select extends SelectHarness {
  /** The check mark of the option with this value. */
  indicator(value: string): HTMLElement | null {
    return this.option(value).querySelector<HTMLElement>('.jn-select-item-indicator')
  }
}
