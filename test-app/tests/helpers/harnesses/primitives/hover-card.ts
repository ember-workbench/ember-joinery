import { triggerEvent } from '@ember/test-helpers'
import { HoverCardHarness } from '@ember-joinery/test-support'

/** The hover card, with the link in its content and a held press. */
export class Card extends HoverCardHarness {
  /** The first link in the card, or `null`. */
  get link(): HTMLAnchorElement | null {
    return this.content?.querySelector('a') ?? null
  }

  /** Starts a press inside the card, and holds it. */
  async pressContent(): Promise<void> {
    await triggerEvent(this.content!, 'pointerdown')
  }

  /** Releases the press, wherever the pointer is. */
  async release(): Promise<void> {
    await triggerEvent(document, 'pointerup')
  }
}
