import { InputOTPHarness } from '@ember-joinery/test-support'

/** The code input, with the icon in its separator. */
export class CodeInput extends InputOTPHarness {
  get separatorIcon(): SVGElement {
    return this.separators[0]!.querySelector('svg')!
  }
}
