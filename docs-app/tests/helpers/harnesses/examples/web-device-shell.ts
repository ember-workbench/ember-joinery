import { triggerKeyEvent } from '@ember/test-helpers'
import { AppShellHarness } from '@ember-joinery/test-support'

/** The device shell of the example, as a page object. */
export class DeviceShell extends AppShellHarness {
  static override named = 'device-shell'

  /** The heading of the page that shows. */
  get heading(): string {
    return this.main.querySelector('h1')!.textContent.trim()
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
