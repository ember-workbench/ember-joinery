import { ButtonHarness, StatusBarHarness } from '@ember-joinery/test-support'

/** The bar: a page object, with the button in its trailing part. */
export class Bar extends StatusBarHarness {
  /** The button in the trailing part. */
  get trailingButton(): ButtonHarness {
    return new ButtonHarness({ within: this.trailing! })
  }
}
