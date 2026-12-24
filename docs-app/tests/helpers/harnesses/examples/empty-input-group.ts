import { EmptyHarness } from '@ember-joinery/test-support'

/** The 404 page, with its link to support. */
export class NotFound extends EmptyHarness {
  get supportLink(): HTMLAnchorElement {
    return this.element.querySelector('a[href="#"]')!
  }
}
