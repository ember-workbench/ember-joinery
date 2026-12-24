import { Harness } from '@ember-joinery/test-support'
import { getRootElement } from '@ember/test-helpers'

/** The rendered example: the story, with the elements the test reads. */
export class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** Each heading, as its tag name and its text, in order. */
  get outline(): string[] {
    return [...this.element.querySelectorAll('h1, h2, h3')].map(
      heading => `${heading.tagName} ${heading.textContent!.trim()}`,
    )
  }

  get lead(): HTMLParagraphElement | null {
    return this.element.querySelectorAll('p')[0] ?? null
  }

  get plan(): HTMLParagraphElement | null {
    return this.element.querySelectorAll('p')[1] ?? null
  }

  get link(): HTMLAnchorElement | null {
    return this.element.querySelector('a')
  }

  get quote(): HTMLQuoteElement | null {
    return this.element.querySelector('blockquote')
  }

  get firstH2(): HTMLHeadingElement | null {
    return this.element.querySelector('h2')
  }

  get listItems(): HTMLLIElement[] {
    return [...this.element.querySelectorAll('ul li')] as HTMLLIElement[]
  }

  get tableRows(): HTMLTableRowElement[] {
    return [...this.element.querySelectorAll('tbody tr')] as HTMLTableRowElement[]
  }
}
