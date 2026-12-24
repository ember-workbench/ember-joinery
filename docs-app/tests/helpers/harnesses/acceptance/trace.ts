import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The Trace page and its parity route: the column that holds the chat's messages. */
export class TracePageHarness extends Harness {
  /** The test's root element. */
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The chat's column of an example on the parity route. */
  parityColumn(example: string): HTMLElement | null {
    return this.element.querySelector<HTMLElement>(`[data-parity="${example}"] > div`)
  }

  /** The chat's column of an example in the guide's frame. */
  columnIn(example: string): HTMLElement | null {
    return this.element.querySelector<HTMLElement>(`[data-example="${example}"] > div`)
  }
}
