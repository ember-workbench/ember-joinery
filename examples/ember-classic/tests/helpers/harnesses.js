import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The app's disclosure, built on the primitives. */
export class DisclosureHarness extends Harness {
  static component = 'disclosure'

  /** The button that opens and closes the content. */
  get trigger() {
    return this.part('trigger')
  }

  /** The content, or `null` when it is closed. */
  get content() {
    return this.queryPart('content')
  }

  /** Clicks the trigger. */
  async toggle() {
    await this.locate('trigger').click()
  }
}

/** The app's popover, on the layering primitives. */
export class TipHarness extends Harness {
  static component = 'tip'

  /** The button that opens and closes the content. */
  get trigger() {
    return this.part('trigger')
  }

  /** The content, or `null` when it is closed. */
  get content() {
    return this.queryPart('content')
  }

  /** Clicks the trigger to open the content. */
  async open() {
    await this.locate('trigger').click()
  }
}

/** The page that the app renders, with the plain elements that the tests read. */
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
