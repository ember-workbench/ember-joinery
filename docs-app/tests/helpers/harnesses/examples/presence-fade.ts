import { click } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The example: a toggle button, and the panel it shows and hides. */
export class FadingPanelHarness extends Harness {
  static component = 'fading-panel'

  get toggle() {
    return this.part('toggle')
  }

  /** The panel, or `null` once it has gone. */
  get panel() {
    return this.queryPart('panel')
  }

  get isOpen() {
    return this.toggle.getAttribute('aria-expanded') === 'true'
  }

  async press() {
    await click(this.toggle)
  }
}
