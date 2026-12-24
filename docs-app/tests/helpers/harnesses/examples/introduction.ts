import { click } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/**
 * A harness drives a component the way a user does, and reads its state through ARIA, the way
 * a screen reader does. Joinery's components come with theirs (`ButtonHarness`…); this is
 * what one looks like inside, for the example's toggle.
 */
export class ToggleButton extends Harness {
  static component = 'toggle' // its data-test-jn
  static named = 'bold' // its data-test-jn-name

  get isPressed() {
    return this.element.getAttribute('aria-pressed') === 'true'
  }

  async press() {
    await click(this.element)
  }
}
