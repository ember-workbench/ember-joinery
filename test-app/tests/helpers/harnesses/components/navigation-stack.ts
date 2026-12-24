import { NavigationStackHarness } from '@ember-joinery/test-support'

/** A stack: a page object, with the icon of its back button. */
export class Stack extends NavigationStackHarness {
  /** The icon of the back button. */
  get backIcon(): SVGElement {
    return this.backButton!.querySelector('svg')!
  }
}
