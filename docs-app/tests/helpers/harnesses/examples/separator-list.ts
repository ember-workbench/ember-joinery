import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The test's root, with the example's description lists. */
export class Page extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The description lists, one for each item. */
  get lists(): HTMLElement[] {
    return [...this.element.querySelectorAll<HTMLElement>('dl')]
  }

  /** The text of each list, with its white space collapsed. */
  get listTexts(): string[] {
    return this.lists.map(list => list.textContent!.replace(/\s+/g, ' ').trim())
  }
}
