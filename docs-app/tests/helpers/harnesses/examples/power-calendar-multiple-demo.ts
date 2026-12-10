import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The rendered example as a whole, with the live count under the calendar. */
export class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The live text that counts the chosen days. */
  get count(): HTMLElement {
    return this.element.querySelector('p[aria-live]')!
  }
}
