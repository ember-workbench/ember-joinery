import { DialogHarness } from '@ember-joinery/test-support'

/** The dialog, with its scrolled text and its footer. */
export class StickyFooterDialog extends DialogHarness {
  /** The box that scrolls the text. */
  get scroller(): HTMLElement {
    return this.content!.querySelector('.overflow-y-auto')!
  }

  /** Whether the text is taller than its box. */
  get overflows(): boolean {
    return this.scroller.scrollHeight > this.scroller.clientHeight
  }

  /** The footer. */
  get footer(): HTMLElement {
    return this.content!.querySelector('[data-slot="dialog-footer"]')!
  }
}
