import { DialogHarness } from '@ember-joinery/test-support'

/** The dialog, with the text that scrolls in it. */
export class Dialog extends DialogHarness {
  get scroller(): HTMLElement | null {
    return this.content?.querySelector<HTMLElement>('.overflow-y-auto') ?? null
  }

  /** Whether the text is taller than its box. */
  get scrolls(): boolean {
    const scroller = this.scroller
    return Boolean(scroller && scroller.scrollHeight > scroller.clientHeight)
  }
}
