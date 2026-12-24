import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The rendered example as a whole, with the paragraph outside the shadow root. */
export class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The paragraph outside the shadow root. */
  get outside(): HTMLElement {
    return this.element.querySelector('p.shadow-demo')!
  }
}
