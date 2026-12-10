import { MessageHarness } from '@ember-joinery/test-support'

/** A message, with the time in its footer. */
export class ChatMessage extends MessageHarness {
  /** The time in the footer. */
  get time(): HTMLElement | null {
    return this.footer.querySelector('span')
  }
}
