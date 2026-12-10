import { triggerEvent } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** Fires a `mousedown` on `element` with `detail` set to the click count. */
export class Presser extends Harness {
  /** Fires a `mousedown` on `element` with a click count of `detail`. */
  async press(element: Element, detail: number): Promise<void> {
    await triggerEvent(element, 'mousedown', { detail })
  }
}
