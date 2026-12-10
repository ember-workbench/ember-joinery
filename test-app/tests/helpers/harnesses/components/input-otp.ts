import { InputOTPHarness } from '@ember-joinery/test-support'

/** The input-otp harness, with the parts these tests read that it has no getter for. */
export class OTPHarness extends InputOTPHarness {
  /** The icon of the first separator. */
  get separatorIcon(): SVGSVGElement | null {
    return this.separators[0]?.querySelector('svg') ?? null
  }

  /** The path of that icon. */
  get separatorPath(): SVGPathElement | null {
    return this.separators[0]?.querySelector('svg path') ?? null
  }

  /** How many icons the first separator draws. */
  get separatorIconCount(): number {
    return this.separators[0]?.querySelectorAll('svg').length ?? 0
  }

  /** How many paths the icons of the first separator have. */
  get separatorPathCount(): number {
    return this.separators[0]?.querySelectorAll('svg path').length ?? 0
  }

  /** The line of the caret that a slot draws. */
  caretLine(index: number): Element | null {
    return this.slot(index).querySelector('.jn-input-otp-caret-line')
  }

  /** The first element in a slot. */
  slotChild(index: number): Element | null {
    return this.slot(index).firstElementChild
  }
}
