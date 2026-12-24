import { Harness } from '@ember-joinery/test-support'
import { getRootElement } from '@ember/test-helpers'

/** The rendered example, with its paragraph. */
export class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  get paragraph(): HTMLParagraphElement | null {
    return this.element.querySelector('p')
  }
}
