import { Harness } from '@ember-joinery/test-support'

/** The name of an element: its `aria-label`, else its text. */
const nameOf = (element: Element) =>
  element.getAttribute('aria-label') || (element.textContent ?? '').replace(/\s+/g, ' ').trim()

/**
 * A region of a shell (a header, a bar, the content) that a page object gives: the tests of the
 * shell rail read which controls are in it.
 *
 *   await new Region(app.header).read('buttons').should.not.include('Compose')
 */
export class Region extends Harness {
  readonly #region: () => Element | null

  /** @param region gives the element. It is read again for each query. */
  constructor(region: () => Element | null) {
    super()
    this.#region = region
  }

  override get element(): HTMLElement {
    const element = this.#region()
    if (!element) throw new Error('Joinery harness: the region is not rendered')
    return element as HTMLElement
  }

  override get exists(): boolean {
    return this.#region() !== null
  }

  /** The names of its buttons, in order. */
  get buttons(): string[] {
    return [...this.element.querySelectorAll('button')].map(nameOf)
  }

  /** Whether it holds an element with this `aria-label`. */
  hasLabel(label: string): boolean {
    return [...this.element.querySelectorAll('[aria-label]')].some(
      element => element.getAttribute('aria-label') === label,
    )
  }

  /** Whether `element` is in it. */
  holds(element: Element | null): boolean {
    return this.element.contains(element)
  }

  override toString(): string {
    return 'the region'
  }
}
