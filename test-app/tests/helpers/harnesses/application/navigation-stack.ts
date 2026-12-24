import { NavigationStackHarness } from '@ember-joinery/test-support'

/** The contacts stack: a page object, with the screen's heading and its links. */
export class Contacts extends NavigationStackHarness {
  static override named = 'contacts'

  /** The heading of the screen on show. */
  get heading(): HTMLElement | null {
    return this.element.querySelector('h1')
  }

  /** Follows the link with this text on the screen on show. */
  async follow(text: string): Promise<void> {
    const link = [...this.element.querySelectorAll('a')].find(
      candidate => candidate.textContent?.trim() === text,
    )
    if (!link) throw new Error(`no link "${text}" in ${this}`)
    await this.locate(link).click()
  }

  /** Whether the document runs a view transition now. */
  get inViewTransition(): boolean {
    return document.documentElement.matches(':active-view-transition')
  }
}
