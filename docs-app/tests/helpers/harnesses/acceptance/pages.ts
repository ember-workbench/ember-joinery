import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** A guide page: its title, its section headings, its examples and the sidebar. */
export class GuidePageHarness extends Harness {
  /** The test's root element. */
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  #first(selector: string): HTMLElement | null {
    return this.element.querySelector<HTMLElement>(selector)
  }

  /** The page's `<h1>`. */
  get title(): HTMLElement | null {
    return this.#first('.guide-prose h1')
  }

  /** The message the guide shows when a page fails. */
  get errorMessage(): HTMLElement | null {
    return this.#first('.guide-error')
  }

  /** The sidebar's link to the page it shows. */
  get activeSidebarLink(): HTMLElement | null {
    return this.#first('.guide-sidebar a.active')
  }

  /** The page's error message, when it has one. */
  get error(): string | undefined {
    return this.errorMessage?.textContent?.trim()
  }

  /** The section headings of the page's own prose, not of an example. */
  get sectionHeadings(): HTMLElement[] {
    return [...this.element.querySelectorAll<HTMLElement>('.guide-prose h2[id]:not(.example h2)')]
  }

  /** The link a heading has to itself. */
  anchorOf(heading: Element): Element | null {
    return heading.querySelector('a.heading-anchor')
  }

  /** Every `<Example>` on the page. */
  get examples(): HTMLElement[] {
    return [...this.element.querySelectorAll<HTMLElement>('[data-test-example]')]
  }

  /** Whether an example still loads its file. */
  isLoading(example: Element): boolean {
    return example.querySelector('.example-loading') !== null
  }

  /** An example's preview: in the page, or in the example's own frame. */
  previewOf(example: Element): Element | null {
    return (
      example.querySelector('.example-preview') ??
      example.querySelector('iframe')?.contentDocument?.querySelector('.example-preview') ??
      null
    )
  }

  /** The labels of the sidebar's sections: each one's text, without the list of its pages. */
  get sidebarSections(): string[] {
    return [...this.element.querySelectorAll('.guide-sidebar nav > ul > li')].map(li =>
      [...li.childNodes]
        .filter(node => !(node instanceof HTMLUListElement))
        .map(node => node.textContent)
        .join('')
        .trim(),
    )
  }
}
