import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The rendered example, with the line that tells what the parent heard. */
export class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  get heard(): HTMLElement | null {
    return this.element.querySelector('[data-test-heard]')
  }
}
