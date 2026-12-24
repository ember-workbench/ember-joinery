import { click, settled } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The text of an element, whitespace collapsed. */
export const textOf = (element: Element) => element.textContent!.replace(/\s+/g, ' ').trim()

/** The demo: its two buttons, what it says about the rows, and the list they render in. */
export class DemoHarness extends Harness {
  static override component = 'incremental-each-demo'

  /** How many rows are in the document: an `IncrementalEach` renders no element of its own. */
  get rowCount(): number {
    return this.queryPart('rows')?.children.length ?? 0
  }

  /** What the demo says about the rows: how many, in how many batches, and whether it's done. */
  get status(): string {
    const status = this.queryPart('status')
    return status ? textOf(status) : ''
  }

  /** The mode the list renders its first batch in, from the button that switches it. */
  get mode(): string {
    return textOf(this.part('mode')).replace('Mode: ', '')
  }

  /** Hides the rows, or shows them again. */
  async toggle(): Promise<void> {
    await click(this.part('toggle'))
  }

  /** Switches the mode; the demo takes a frame to empty the list and start again. */
  async switchMode(): Promise<void> {
    await click(this.part('mode'))
    await new Promise(requestAnimationFrame)
    await settled()
  }
}
