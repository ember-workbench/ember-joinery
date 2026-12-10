import { triggerEvent } from '@ember/test-helpers'
import { DialogHarness } from '@ember-joinery/test-support'

/** A dialog, with the elements of its content that the harness does not give. */
export class DialogParts extends DialogHarness {
  /** The first `<input>` in the content. */
  get input(): HTMLInputElement | null {
    return this.content?.querySelector('input') ?? null
  }

  /** The first link in the content. */
  get link(): HTMLAnchorElement | null {
    return this.content?.querySelector('a') ?? null
  }

  /** The first button in the content. */
  get button(): HTMLButtonElement | null {
    return this.content?.querySelector('button') ?? null
  }

  /** The submit button in the content with this `value`. */
  submitter(value: string): HTMLButtonElement | null {
    return this.content?.querySelector<HTMLButtonElement>(`button[value="${value}"]`) ?? null
  }

  /** A press of a pointer on the overlay, with these event options. */
  async pressOverlay(options: { button: number; pointerType: string }): Promise<void> {
    await triggerEvent(this.overlay!, 'pointerdown', options)
  }

  /** Whether the overlay is an open popover, in the top layer. */
  get isOverlayOpen(): boolean {
    return this.overlay?.matches(':popover-open') ?? false
  }
}
