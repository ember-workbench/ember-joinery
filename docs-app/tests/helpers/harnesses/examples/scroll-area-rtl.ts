import { ScrollAreaHarness } from '@ember-joinery/test-support'

/** The scroll area, with its heading and the box of the heading's words. */
export class TagsArea extends ScrollAreaHarness {
  get heading(): HTMLElement {
    return this.viewport.querySelector('h4')!
  }

  /** Where the words of the heading are, which can be narrower than its box. */
  get headingWords(): DOMRect {
    const words = this.element.ownerDocument.createRange()
    words.selectNodeContents(this.heading)
    return words.getBoundingClientRect()
  }
}
