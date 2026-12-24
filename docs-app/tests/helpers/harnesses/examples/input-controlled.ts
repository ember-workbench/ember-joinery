import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The test's root, with the profile link that the example shows. */
export class Page extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The profile link, made from the username. */
  get profile(): HTMLElement {
    return this.element.querySelector<HTMLElement>('[data-test-username]')!
  }
}
