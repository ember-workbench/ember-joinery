import { AlertHarness } from '@ember-joinery/test-support'

/** An alert, with its leading icon. */
export class IconAlert extends AlertHarness {
  get icon(): SVGElement {
    return this.element.querySelector(':scope > svg')!
  }
}
