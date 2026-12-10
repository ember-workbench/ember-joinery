import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The rendered example as a whole, with its own send button. */
export class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The example's own button, outside the scroller's parts. */
  get send(): HTMLElement {
    return this.element.querySelector('button:not([data-test-jn-part])')!
  }
}
