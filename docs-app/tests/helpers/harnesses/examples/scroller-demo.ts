import { click } from '@ember/test-helpers'
import { Harness, ScrollerHarness, child } from '@ember-joinery/test-support'

export type Edge = 'left' | 'right' | 'top' | 'bottom'

/** The demo: a Scroller, and four buttons beside it that scroll it to each edge. */
export class ScrollerDemoHarness extends Harness {
  static override component = 'scroller-demo'

  @child(ScrollerHarness) declare scroller: ScrollerHarness

  /** The button that scrolls to `edge`. */
  button(edge: Edge): HTMLElement {
    return this.part('scroll-to', edge)
  }

  /** Presses the button for `edge`; the click waits for the scroll to end, a smooth one too. */
  async scrollTo(edge: Edge): Promise<void> {
    await click(this.button(edge))
  }
}
