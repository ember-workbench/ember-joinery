import { RatingHarness } from '@ember-joinery/test-support'

/** The rating, with the elements inside its items that the tests read. */
export class RatingParts extends RatingHarness {
  /** The icon of the item worth `value`: the part hidden from assistive technology. */
  iconOf(value: number): HTMLElement | null {
    return this.item(value).querySelector('[aria-hidden="true"]')
  }

  /** The `[data-face]` element of the item worth `value`, or `null`. */
  faceOf(value: number): HTMLElement | null {
    return this.item(value).querySelector('[data-face]')
  }

  /** The checked radio, or `null` when no radio is checked. */
  get checked(): HTMLInputElement | null {
    return this.element.querySelector('input:checked')
  }

  /** The `<legend>`. */
  get legend(): HTMLLegendElement | null {
    return this.element.querySelector('legend')
  }

  /** Clicks the radio of the item worth `value` itself, as a person does. */
  async clickInput(value: number): Promise<void> {
    await this.locate(this.input(value)).click()
  }
}
