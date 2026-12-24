import { click } from '@ember/test-helpers'
import { Harness, StickyFooterHarness, child } from '@ember-joinery/test-support'

/**
 * The example: its StickyFooter, and the two buttons in its content. The StickyFooter is a
 * wrapper, so the buttons are the example's parts.
 */
export class DemoHarness extends Harness {
  static override component = 'sticky-footer-demo'

  @child(StickyFooterHarness) declare layout: StickyFooterHarness

  async add(times = 1): Promise<void> {
    for (let i = 0; i < times; i++) await click(this.part('add-content'))
  }

  async remove(times = 1): Promise<void> {
    for (let i = 0; i < times; i++) await click(this.part('remove-content'))
  }
}
