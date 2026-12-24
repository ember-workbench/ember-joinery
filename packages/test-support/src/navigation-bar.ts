import { Harness } from './harness.ts'

function text(element: Element | null): string {
  return (element?.textContent ?? '').replace(/\s+/g, ' ').trim()
}

/**
 * Drives a `<NavigationBar>` from `@ember-joinery/ember`: reads its title and its large title,
 * and reaches its parts.
 *
 *   const bar = new NavigationBarHarness('contacts') // <NavigationBar @name="contacts">
 *   assert.strictEqual(bar.title, 'Contacts')
 *   assert.true(bar.hasLargeTitle)
 *   await bar.find(ButtonHarness, 'add').click()
 */
export class NavigationBarHarness extends Harness {
  static override component = 'navigation-bar'

  /** The title's text, or `''` without one. */
  get title(): string {
    return text(this.titleElement)
  }

  /** The title's element, a heading, or `null`. */
  get titleElement(): HTMLElement | null {
    return this.queryPart('title')
  }

  /** The start of the bar, or `null`. */
  get leading(): HTMLElement | null {
    return this.queryPart('leading')
  }

  /** The end of the bar, or `null`. */
  get trailing(): HTMLElement | null {
    return this.queryPart('trailing')
  }

  /** Whether the bar is for a screen with a large title (`@largeTitle`). */
  get hasLargeTitle(): boolean {
    return this.element.hasAttribute('data-large-title')
  }

  /** The large title's element: the first one after the bar in the document, or `null`. */
  get largeTitleElement(): HTMLElement | null {
    if (!this.hasLargeTitle) return null
    const bar = this.element
    const all = bar.ownerDocument.querySelectorAll<HTMLElement>(
      '[data-slot="navigation-bar-large-title"]',
    )
    return (
      [...all].find(
        element => bar.compareDocumentPosition(element) & Node.DOCUMENT_POSITION_FOLLOWING,
      ) ?? null
    )
  }

  /** The large title's text, or `''` without one. */
  get largeTitle(): string {
    return text(this.largeTitleElement)
  }

  /** Whether the bar stays at the top while the content scrolls (`position: sticky`). */
  get isSticky(): boolean {
    return getComputedStyle(this.element).position === 'sticky'
  }
}
