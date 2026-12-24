import { Harness } from './harness.ts'
import { sendPointer } from './send-pointer.ts'

/** How a pull goes. */
export interface PullOptions {
  /** `touch` (the default), `pen` or `mouse`. A mouse does not pull. */
  pointerType?: 'touch' | 'pen' | 'mouse'
}

/**
 * Drives a `<PullToRefresh>` from `@ember-joinery/ember`: reads its state and what it announces,
 * and pulls it as a finger does.
 *
 *   const feed = new PullToRefreshHarness('feed') // <PullToRefresh @name="feed">
 *   await feed.refresh()
 *   assert.true(feed.isRefreshing)
 *   assert.strictEqual(feed.announcement, 'Refreshing')
 *
 * It wraps the content, so the parts inside it still belong to the components around them; its
 * own elements are found by their `data-jn-pull-to-refresh-*` attributes.
 */
export class PullToRefreshHarness extends Harness {
  static override component = 'pull-to-refresh'

  #own(name: string): HTMLElement {
    const element = this.element.querySelector<HTMLElement>(
      `:scope > [data-jn-pull-to-refresh-${name}]`,
    )
    if (!element) throw new Error(`Joinery harness: no ${name} in ${this}`)
    return element
  }

  /** Its state: `idle`, `pulling`, `armed` or `refreshing`. */
  get state(): string | null {
    return this.element.getAttribute('data-state')
  }

  /** Whether a refresh is in progress. */
  get isRefreshing(): boolean {
    return this.state === 'refreshing'
  }

  /** What its live region says: `Refreshing`, then `Updated`, or `''`. */
  get announcement(): string {
    return (this.status.textContent ?? '').trim()
  }

  /** The indicator at the top. */
  get indicator(): HTMLElement {
    return this.#own('indicator')
  }

  /** The live region. */
  get status(): HTMLElement {
    return this.#own('status')
  }

  /**
   * Pulls it down by `distance` pixels of finger movement, then releases. The indicator moves
   * half as far, so a pull refreshes when `distance` is twice the threshold or more.
   */
  async pull(distance: number, { pointerType = 'touch' }: PullOptions = {}): Promise<void> {
    const target = this.element
    const rect = target.getBoundingClientRect()
    const clientX = rect.left + rect.width / 2
    const at = (moved: number): PointerEventInit => ({
      clientX,
      clientY: rect.top + 1 + moved,
      pointerType,
    })
    await sendPointer(target, 'pointerdown', at(0))
    await sendPointer(target, 'pointermove', at(distance / 2))
    await sendPointer(target, 'pointermove', at(distance))
    await sendPointer(target, 'pointerup', { ...at(distance), buttons: 0 })
  }

  /** Pulls it far enough to refresh. */
  async refresh(): Promise<void> {
    await this.pull(1000)
  }
}
