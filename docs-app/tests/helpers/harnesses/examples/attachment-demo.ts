import { AttachmentHarness } from '@ember-joinery/test-support'

/** An attachment, with the spinner in its media. */
export class Attachment extends AttachmentHarness {
  get spinner(): HTMLElement | null {
    return this.media.querySelector('[role="status"]')
  }
}
