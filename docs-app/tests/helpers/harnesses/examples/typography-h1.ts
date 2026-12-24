import { Harness } from '@ember-joinery/test-support'
import { getRootElement } from '@ember/test-helpers'

/** The rendered example, with its title. */
export class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  get heading(): HTMLHeadingElement | null {
    return this.element.querySelector('h1')
  }
}
