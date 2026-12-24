import { triggerEvent } from '@ember/test-helpers'
import { LabelHarness } from '@ember-joinery/test-support'

/** A label that a test can press with a click count, as a double click does. */
export class PressedLabel extends LabelHarness {
  /** Fires a `mousedown` with `detail` set to the click count. */
  async press(detail: number): Promise<void> {
    await triggerEvent(this.element, 'mousedown', { detail })
  }
}
