import { NavigationBarHarness } from '@ember-joinery/test-support'

/** A bar in a scroll container: a page object, with that container. */
export class ScrolledBar extends NavigationBarHarness {
  /** The scroll container around the bar. */
  get scroller(): HTMLElement {
    return this.element.closest<HTMLElement>('[data-scroller]')!
  }

  /** How many level-one headings the scroll container holds. */
  get headingCount(): number {
    return this.scroller.getElementsByTagName('h1').length
  }
}
