import { Harness } from './harness.ts'

function text(element: Element | null): string {
  return (element?.textContent ?? '').replace(/\s+/g, ' ').trim()
}

/**
 * Drives a `<Page>` from `@ember-joinery/ember`: reads its title and description, and reaches
 * its parts.
 *
 *   const page = new PageHarness('contacts') // <Page @name="contacts">
 *   assert.strictEqual(page.title, 'Contacts')
 *   await page.find(ButtonHarness, 'add').click()
 *
 * A page wraps a screen's content, so the parts inside it still belong to the components around
 * them; its own parts are found by their `data-jn-page-*` attributes. A page object can extend
 * this class and declare the screen's components with `@child`.
 */
export class PageHarness extends Harness {
  static override component = 'page'

  #query(part: string): HTMLElement | null {
    return this.element.querySelector<HTMLElement>(
      `:scope > [data-jn-page-${part}], :scope > [data-jn-page-header] > [data-jn-page-${part}]`,
    )
  }

  #part(part: string): HTMLElement {
    const element = this.#query(part)
    if (!element) throw new Error(`Joinery harness: no ${part} in ${this}`)
    return element
  }

  /** Its `@variant`: `panel` or `settings`. */
  get variant(): string | null {
    return this.element.getAttribute('data-variant')
  }

  /** Its title's text, or `''` without one. */
  get title(): string {
    return text(this.#query('title'))
  }

  /** Its description's text, or `''` without one. */
  get description(): string {
    return text(this.#query('description'))
  }

  /** Whether its header stays at the top while the body scrolls. */
  get isHeaderSticky(): boolean {
    return this.#query('header')?.hasAttribute('data-sticky') ?? false
  }

  /** The header. Throws when it has none. */
  get header(): HTMLElement {
    return this.#part('header')
  }

  /** The nav, before the title. Throws when it has none. */
  get nav(): HTMLElement {
    return this.#part('nav')
  }

  /** The title's element. Throws when it has none. */
  get titleElement(): HTMLElement {
    return this.#part('title')
  }

  /** The actions' container. Throws when it has none. */
  get actions(): HTMLElement {
    return this.#part('actions')
  }

  /** The row under the header's text. Throws when it has none. */
  get headerFooter(): HTMLElement {
    return this.#part('header-footer')
  }

  /** The body. Throws when it has none. */
  get body(): HTMLElement {
    return this.#part('body')
  }
}
