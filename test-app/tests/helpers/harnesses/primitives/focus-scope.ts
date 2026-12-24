import { Harness } from '@ember-joinery/test-support'

/** The focus guards in the page: at the ends of <body>, outside the test's root. */
export class FocusGuardsHarness extends Harness {
  /** Every focus guard, in document order. */
  get guards(): HTMLElement[] {
    return [...document.querySelectorAll<HTMLElement>('[data-jn-focus-guard]')]
  }
}
