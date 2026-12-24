import { click } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The example's mode toggle: one pressed option, and a line saying what the page is. */
export class ModeToggleHarness extends Harness {
  static component = 'mode-toggle'

  /** The option that is pressed: `light`, `dark` or `system`. */
  get chosen() {
    const option = this.parts('option').find(
      button => button.getAttribute('aria-pressed') === 'true',
    )
    return option?.getAttribute('data-test-jn-value')
  }

  get status() {
    return this.part('status').textContent!.trim()
  }

  async choose(preference: 'light' | 'dark' | 'system') {
    await click(this.part('option', preference))
  }
}
