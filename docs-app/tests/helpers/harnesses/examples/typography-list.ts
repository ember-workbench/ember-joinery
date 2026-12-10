import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The rendered example as a whole: the list and its items. */
export class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The list. */
  get list(): HTMLElement {
    return this.element.querySelector('ul')!
  }

  /** The first item. */
  get firstItem(): HTMLElement {
    return this.element.querySelector('li')!
  }

  /** The text of each item, in order. */
  get itemTexts(): string[] {
    return [...this.element.querySelectorAll('li')].map(li => li.textContent!.trim())
  }
}
