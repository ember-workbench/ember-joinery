import { ScrollAreaHarness } from '@ember-joinery/test-support'

/** The scroll area, with the heading of its list. */
export class TagList extends ScrollAreaHarness {
  /** The heading of the list. */
  get heading(): HTMLElement | null {
    return this.viewport.querySelector('h4')
  }
}
