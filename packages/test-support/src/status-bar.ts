import { Harness } from './harness.ts'
import { textOf } from './-private/checkable.ts'

/**
 * Reads a `<StatusBar>` from `@ember-joinery/ember`: its items and its parts.
 *
 *   const bar = new StatusBarHarness('status') // <StatusBar @name="status">
 *   assert.deepEqual(bar.items, ['main', 'Saved'])
 *   assert.strictEqual(bar.liveText, 'Saved')
 */
export class StatusBarHarness extends Harness {
  static override component = 'status-bar'

  #query(part: string): HTMLElement | null {
    return this.element.querySelector<HTMLElement>(`[data-jn-status-bar-${part}]`)
  }

  /** Each item's element, in order. */
  get itemElements(): HTMLElement[] {
    return [...this.element.querySelectorAll<HTMLElement>('[data-jn-status-bar-item]')]
  }

  /** Each item's text, in order. */
  get items(): string[] {
    return this.itemElements.map(textOf)
  }

  /** The text of its live items (`role="status"`), which assistive technology announces. */
  get liveText(): string {
    return this.itemElements
      .filter(item => item.getAttribute('role') === 'status')
      .map(textOf)
      .join(' ')
  }

  /** The `Leading` part, or `null`. */
  get leading(): HTMLElement | null {
    return this.#query('leading')
  }

  /** The `Center` part, or `null`. */
  get center(): HTMLElement | null {
    return this.#query('center')
  }

  /** The `Trailing` part, or `null`. */
  get trailing(): HTMLElement | null {
    return this.#query('trailing')
  }
}
