import { AppShellHarness } from '@ember-joinery/test-support'

/** The photos app's shell: a page object, with the current tab of its footer. */
export class Photos extends AppShellHarness {
  /** The tab in the footer that has `aria-current="page"`. */
  get currentTab(): HTMLElement | null {
    return this.footer.querySelector('[aria-current="page"]')
  }

  /** Whether the content holds more than it shows. */
  get contentOverflows(): boolean {
    return this.main.scrollHeight > this.main.clientHeight
  }
}
