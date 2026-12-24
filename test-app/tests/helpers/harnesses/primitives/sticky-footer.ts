import { Harness, StickyFooterHarness } from '@ember-joinery/test-support'

/** The test's own `data-test-jn="app"` element, around the layout. */
export class AppHarness extends Harness {
  static override component = 'app'
}

/** The layout, with the grid that holds its content and its footer. */
export class LayoutHarness extends StickyFooterHarness {
  /** The grid around the content and the footer. */
  get container(): HTMLElement {
    return this.content.parentElement!
  }
}
