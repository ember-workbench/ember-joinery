import { click } from '@ember/test-helpers'
import { Harness, StickyFooterHarness, child } from '@ember-joinery/test-support'

/**
 * The example: its StickyFooter, and the button in its content that adds paragraphs. The
 * StickyFooter is a wrapper, so the button is the example's part.
 */
export class RevealingDemoHarness extends Harness {
  static override component = 'sticky-footer-revealing'

  @child(StickyFooterHarness) declare layout: StickyFooterHarness

  async add(times = 1): Promise<void> {
    for (let i = 0; i < times; i++) await click(this.part('add-content'))
  }

  /** How far the footer's bottom is above the bottom of the layout's view, in CSS pixels. */
  get footerRaised(): number {
    const { element, footer } = this.layout
    const box = footer.getBoundingClientRect()
    const view = element.getBoundingClientRect()
    const scale = view.height / element.offsetHeight
    return Math.round((view.bottom - box.bottom) / scale)
  }
}
