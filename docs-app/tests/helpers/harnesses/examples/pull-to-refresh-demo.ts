import { ButtonHarness, PullToRefreshHarness, child } from '@ember-joinery/test-support'

/** The feed: a page object, with its Refresh button and its messages. */
export class Feed extends PullToRefreshHarness {
  @child(ButtonHarness) declare refreshButton: ButtonHarness

  /** The messages: the list items in the feed. */
  get messages(): HTMLElement[] {
    return [...this.element.querySelectorAll<HTMLElement>('li')]
  }
}
