import { PhoneInputHarness } from '@ember-joinery/maskito/test-support'

/** A phone input, with the inner elements that the test reads. */
export class Phone extends PhoneInputHarness {
  /** The Input Group addon that holds the country picker. */
  get addon(): HTMLElement {
    return this.picker.trigger.parentElement!
  }

  /** The flag in the picker's option for a country. */
  optionFlag(country: string): Element | null {
    return this.picker.option(country).querySelector('.jn-phone-input-flag')
  }
}
