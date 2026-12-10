import { Harness } from '@ember-joinery/test-support'
import { getRootElement } from '@ember/test-helpers'

/** The rendered example, with the elements the test reads. */
export class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  get heading(): HTMLHeadingElement | null {
    return this.element.querySelector('h1')
  }

  get subheadings(): HTMLHeadingElement[] {
    return [...this.element.querySelectorAll('h3')] as HTMLHeadingElement[]
  }

  get quote(): HTMLQuoteElement | null {
    return this.element.querySelector('blockquote')
  }

  get list(): HTMLUListElement | null {
    return this.element.querySelector('ul')
  }

  /** The first cell of the table. */
  get cell(): HTMLTableCellElement | null {
    return this.element.querySelector('td')
  }

  /** The row of the first cell. */
  get row(): HTMLTableRowElement | null {
    return this.cell?.closest('tr') ?? null
  }

  get link(): HTMLAnchorElement | null {
    return this.element.querySelector('a')
  }
}
