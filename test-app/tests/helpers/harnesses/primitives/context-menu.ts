import { settled } from '@ember/test-helpers'
import { ContextMenuHarness } from '@ember-joinery/test-support'

/** A context menu, with the raw events that its harness does not send. */
export class RawContextMenuHarness extends ContextMenuHarness {
  /** Sends a `contextmenu` event to the trigger, and gives the event back. */
  async rightClick(): Promise<MouseEvent> {
    const event = new MouseEvent('contextmenu', { bubbles: true, cancelable: true })
    this.trigger.dispatchEvent(event)
    await settled()
    return event
  }

  /**
   * Sends pointer events to the trigger at (160, 140), one after the other, then waits. It does
   * not wait between them, so a long press does not start its timer first.
   */
  async pointer(pointerType: 'touch' | 'mouse', ...types: string[]): Promise<void> {
    const init = { bubbles: true, clientX: 160, clientY: 140, pointerId: 1, pointerType }
    for (const type of types) this.trigger.dispatchEvent(new PointerEvent(type, init))
    await settled()
  }
}
