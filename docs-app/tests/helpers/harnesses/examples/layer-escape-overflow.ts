import { click } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The example's card, the button in it, and the popover the button opens. */
export class ClippingCardHarness extends Harness {
  static component = 'clipping-card'

  get trigger() {
    return this.part('trigger')
  }

  /** The popover, or `null` while it is closed. */
  get popover() {
    return this.queryPart('popover')
  }

  get isOpen() {
    return this.trigger.getAttribute('aria-expanded') === 'true'
  }

  async toggle() {
    await click(this.trigger)
  }
}
