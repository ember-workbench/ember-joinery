import { Harness } from './harness.ts'
import { textOf } from './-private/checkable.ts'

/**
 * Reads a `<TitleBar>` from `@ember-joinery/ember`: its title, how it is laid out, and its
 * parts.
 *
 *   const bar = new TitleBarHarness('main') // <TitleBar @name="main">
 *   assert.strictEqual(bar.title, 'Inbox')
 *   assert.strictEqual(bar.variant, 'unified')
 *   assert.false(bar.isInactive)
 *
 * The bar wraps the app's controls, so its own parts are found by their `data-jn-title-bar-*`
 * attributes. A component in one of its parts has a harness of its own:
 * `bar.find(ToolbarHarness)`.
 */
export class TitleBarHarness extends Harness {
  static override component = 'title-bar'

  #query(part: string): HTMLElement | null {
    return this.element.querySelector<HTMLElement>(`[data-jn-title-bar-${part}]`)
  }

  /** The title's text, or `''` when it has none. */
  get title(): string {
    const title = this.#query('title')
    return title ? textOf(title) : ''
  }

  /** The subtitle's text, or `''` when it has none. */
  get subtitle(): string {
    const subtitle = this.#query('subtitle')
    return subtitle ? textOf(subtitle) : ''
  }

  /** Its `@variant`: `unified`, `unified-compact` or `expanded`. */
  get variant(): string | null {
    return this.element.getAttribute('data-variant')
  }

  /** Its `@controls`: `none`, `start` or `overlay`. */
  get controls(): string | null {
    return this.element.getAttribute('data-controls')
  }

  /** Whether it has the inactive look: the window has no focus, or `@inactive`. */
  get isInactive(): boolean {
    return this.element.hasAttribute('data-inactive')
  }

  /** Whether it is a drag region. */
  get isDraggable(): boolean {
    return this.element.hasAttribute('data-draggable')
  }

  /** The title's element. Throws when it has none. */
  get titleElement(): HTMLElement {
    const title = this.#query('title')
    if (!title) throw new Error(`Joinery harness: no title in ${this}`)
    return title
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

  /** The `Toolbar` row part, or `null`. */
  get toolbar(): HTMLElement | null {
    return this.#query('toolbar')
  }

  /** The `TrafficLights` part, or `null`. */
  get trafficLights(): HTMLElement | null {
    return this.#query('traffic-lights')
  }
}
