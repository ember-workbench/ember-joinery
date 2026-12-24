import { PageHarness } from '@ember-joinery/test-support'

/** A page whose body holds a paragraph: a page object, with that paragraph. */
export class ParagraphPage extends PageHarness {
  /** The first paragraph in the body. */
  get paragraph(): HTMLElement {
    return this.body.querySelector('p')!
  }
}
