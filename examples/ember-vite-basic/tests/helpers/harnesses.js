import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The page that the app renders. */
export class PageHarness extends Harness {
  /** The test root. */
  get element() {
    return getRootElement()
  }

  /** The main heading of the page. */
  get heading() {
    return this.element.querySelector('h1')
  }
}
