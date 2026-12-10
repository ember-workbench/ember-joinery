import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The rendered example, with the line that counts the days off. */
export class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  get summary(): HTMLParagraphElement | null {
    return this.element.querySelector('p')
  }
}
