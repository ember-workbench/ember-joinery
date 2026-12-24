import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The rendered example as a whole, with its code. */
export class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The inline code. */
  get code(): HTMLElement {
    return this.element.querySelector('code')!
  }
}
