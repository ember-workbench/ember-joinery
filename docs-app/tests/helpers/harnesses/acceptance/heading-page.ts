import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The Heading page of the guide: its own headings and the headings of its examples. */
export class HeadingPageHarness extends Harness {
  /** The test's root element. */
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** How many `<h1>` elements the page has. */
  get h1Count(): number {
    return this.element.querySelectorAll('h1').length
  }

  /** The preview of an `<Example>` on the page. */
  previewOf(example: string): HTMLElement | null {
    return this.element.querySelector<HTMLElement>(
      `[data-test-example="${example}"] .example-preview`,
    )
  }

  /** The levels of the headings an `<Example>` on the page shows, in order. */
  levelsIn(example: string): number[] {
    const preview = this.previewOf(example)
    if (!preview) return []
    return [...preview.querySelectorAll(':is(h1, h2, h3, h4, h5, h6)')].map(heading =>
      Number(heading.localName.slice(1)),
    )
  }
}
