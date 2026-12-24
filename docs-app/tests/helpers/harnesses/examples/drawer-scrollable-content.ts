import { DrawerHarness } from '@ember-joinery/test-support'

/** The drawer, with the text that scrolls and the footer below it. */
export class ScrollableDrawer extends DrawerHarness {
  get scroller(): HTMLElement {
    return this.content!.querySelector<HTMLElement>('.overflow-y-auto')!
  }

  get paragraphs(): HTMLElement[] {
    return Array.from(this.scroller.querySelectorAll('p'))
  }

  get scrolls(): boolean {
    return this.scroller.scrollHeight > this.scroller.clientHeight
  }

  get footerElement(): HTMLElement {
    return this.content!.querySelector<HTMLElement>('[data-slot="drawer-footer"]')!
  }
}
