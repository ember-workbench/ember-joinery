import { PullToRefreshHarness } from '@ember-joinery/test-support'

/** A pull to refresh: a page object, with what the tests put in it and around it. */
export class Feed extends PullToRefreshHarness {
  /** The list in the content. */
  get list(): HTMLElement | null {
    return this.element.querySelector('ul')
  }

  /** The test's content block, `#content`. */
  get content(): HTMLElement {
    return this.element.querySelector<HTMLElement>('#content')!
  }

  /** The test's own indicator block, `#mine`. */
  get ownIndicator(): HTMLElement | null {
    return this.element.querySelector('#mine')
  }

  /** The test's `<output>`, which shows the yielded state. */
  get output(): HTMLOutputElement | null {
    return this.element.querySelector('output')
  }

  /** The test's scroll container around it, `#outer`. */
  get outer(): HTMLElement {
    return this.element.closest<HTMLElement>('#outer')!
  }
}
