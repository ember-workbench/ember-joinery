import { PageHarness } from '@ember-joinery/test-support'

/** The activity page: a page object, with the items of its body. */
export class ActivityPage extends PageHarness {
  /** The list items in the body. */
  get items(): HTMLElement[] {
    return [...this.body.querySelectorAll<HTMLElement>('li')]
  }
}
