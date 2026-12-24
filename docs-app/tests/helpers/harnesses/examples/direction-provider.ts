import { click } from '@ember/test-helpers'
import { Harness, child } from '@ember-joinery/test-support'

/**
 * The card inside the provider. The provider wraps content and has no harness of its own, so
 * the test reads the direction where it matters: in the content.
 */
export class DirectionCardHarness extends Harness {
  static component = 'direction-card'

  /** The direction the browser lays the card out in. */
  get layout() {
    return getComputedStyle(this.element).direction
  }

  /** Presses the card's button, which reads the direction with getDirection(). */
  async readDirection() {
    await click(this.part('read'))
    return this.part('result').textContent!.replace('getDirection() →', '').trim()
  }
}

export class DirectionExampleHarness extends Harness {
  static component = 'direction-example'

  @child(DirectionCardHarness) declare card: DirectionCardHarness

  async switchDirection() {
    await click(this.part('switch'))
  }
}
