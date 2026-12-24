import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The test's root element. */
export class Page extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The contacts in the list under the bar. The list is beside the bar, not in it. */
  get contacts(): HTMLElement[] {
    return [...this.element.querySelectorAll<HTMLElement>('li')]
  }
}
