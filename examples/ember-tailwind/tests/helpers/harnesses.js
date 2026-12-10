import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The page or the rendered template, with the plain elements that the tests read. */
export class PageHarness extends Harness {
  /** The test root. */
  get element() {
    return getRootElement()
  }

  /** The main heading of the page. */
  get heading() {
    return this.element.querySelector('h1')
  }

  /** The intro paragraph, which has the `text-muted-foreground` class. */
  get intro() {
    return this.element.querySelector('main > p')
  }

  /** Every button in the root, in document order. */
  get buttons() {
    return [...this.element.querySelectorAll('button')]
  }
}
