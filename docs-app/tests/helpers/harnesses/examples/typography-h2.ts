import { Harness } from '@ember-joinery/test-support'
import { getRootElement } from '@ember/test-helpers'

/** The test's root element. */
export class Page extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  get heading(): HTMLElement {
    return this.element.querySelector('h2')!
  }
}
