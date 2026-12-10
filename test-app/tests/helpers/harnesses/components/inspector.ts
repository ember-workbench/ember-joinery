import { triggerKeyEvent } from '@ember/test-helpers'
import { InspectorHarness } from '@ember-joinery/test-support'

/** An inspector: a page object, with its title element and the test's own buttons. */
export class TestInspector extends InspectorHarness {
  /** The pane's title element, or `null`. */
  get titleElement(): HTMLElement | null {
    return this.pane?.querySelector('[data-jn-inspector-title]') ?? null
  }

  /** The test's Hide button in the pane, which calls `setOpen(false)`. */
  get hideButton(): HTMLElement | null {
    return this.pane?.querySelector<HTMLElement>('[data-test-hide]') ?? null
  }

  /** The test's Toggle button in the content, which calls `toggle`. */
  get toggleButton(): HTMLElement | null {
    return this.content.querySelector<HTMLElement>('[data-test-toggle]')
  }

  /** The test's chip in the content, which calls `setOpen(true)`. */
  get chip(): HTMLElement | null {
    return this.content.querySelector<HTMLElement>('[data-test-chip]')
  }

  /** The test's box around the inspector, whose width the test changes. */
  get box(): HTMLElement {
    return this.element.closest<HTMLElement>('[data-test-box]')!
  }

  /** Clicks the test's Hide button. */
  async hide(): Promise<void> {
    await this.locate(this.hideButton).click()
  }

  /** Clicks the test's Toggle button. */
  async pressToggle(): Promise<void> {
    await this.locate(this.toggleButton).click()
  }

  /** Clicks the test's chip. */
  async pressChip(): Promise<void> {
    await this.locate(this.chip).click()
  }

  /** Presses `key` on the page, as the inspector's keyboard shortcut listens there. */
  async pressOnPage(key: string, modifiers: Parameters<typeof triggerKeyEvent>[3]): Promise<void> {
    await triggerKeyEvent(document.body, 'keydown', key, modifiers)
  }
}
