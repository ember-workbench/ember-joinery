import { Harness } from '@ember-joinery/test-support'

/** Markup outside the document, as Heading sees it. */
export class MarkupHarness extends Harness {
  readonly #root = document.createElement('div')

  constructor(html: string) {
    super()
    this.#root.innerHTML = html
  }

  override get element(): HTMLElement {
    return this.#root
  }

  /** A text node at the end of the last `<section>`, as Heading renders one. */
  markerInLastSection(): Text {
    const marker = document.createTextNode('')
    ;[...this.#root.querySelectorAll('section')].at(-1)!.append(marker)
    return marker
  }
}

/** A card: the root of a component with `data-test-jn="card"`. */
export class CardHarness extends Harness {
  static override component = 'card'
}
