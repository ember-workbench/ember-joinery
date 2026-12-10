import { click, triggerKeyEvent } from '@ember/test-helpers'
import { AppShellHarness } from '@ember-joinery/test-support'

/** The device shell of the example, as a page object. */
export class DeviceShell extends AppShellHarness {
  static override named = 'device-shell'

  /** The heading of the page that shows: the top page of the stack of the chosen section. */
  get heading(): string {
    const pages = this.main.querySelectorAll('[data-jn-shell-stack][data-active] > [data-test-jn]')
    return pages[pages.length - 1]!.querySelector('h1')!.textContent.trim()
  }

  /** Presses the row with this title in the page that shows. */
  async openRow(title: string): Promise<void> {
    const pages = this.main.querySelectorAll('[data-jn-shell-stack][data-active] > [data-test-jn]')
    const row = [...pages[pages.length - 1]!.querySelectorAll('button')].find(
      button => button.querySelector('b')?.textContent.trim() === title,
    )
    if (!row) throw new Error(`no row "${title}" in the page that shows`)
    await click(row)
  }

  /** The text of each button in the shell, in order. */
  get buttons(): string[] {
    return [...this.element.querySelectorAll('button')].map(button => button.textContent.trim())
  }

  /** Whether the content holds `element`. */
  hasInMain(element: Element): boolean {
    return this.main.contains(element)
  }

  /** Presses Escape where the focus is. */
  async pressEscape(): Promise<void> {
    const document = this.element.ownerDocument
    await triggerKeyEvent(document.activeElement ?? document.body, 'keydown', 'Escape')
  }
}
