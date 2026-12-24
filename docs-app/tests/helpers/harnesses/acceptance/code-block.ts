import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The Code Block page and its parity route: the bare text beside the examples' blocks. */
export class CodeBlockPageHarness extends Harness {
  /** The test's root element. */
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The heading on the parity route's stage. */
  get heading(): HTMLElement | null {
    return this.element.querySelector<HTMLElement>('[data-parity] h3')
  }

  /** The paragraph on the parity route's stage. */
  get paragraph(): HTMLElement | null {
    return this.element.querySelector<HTMLElement>('[data-parity] p')
  }

  /** The inline code in the paragraph on the parity route's stage. */
  get inlineCode(): HTMLElement | null {
    return this.element.querySelector<HTMLElement>('[data-parity] p > code')
  }

  /** The heading of an example in the guide's frame. */
  headingIn(example: string): HTMLElement | null {
    return this.element.querySelector<HTMLElement>(`[data-example="${example}"] h3`)
  }

  /** The paragraph of an example in the guide's frame. */
  paragraphIn(example: string): HTMLElement | null {
    return this.element.querySelector<HTMLElement>(`[data-example="${example}"] p`)
  }
}
