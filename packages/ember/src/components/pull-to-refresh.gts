import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import { isDestroyed, isDestroying } from '@ember/destroyable'
import { ArrowDown } from 'lucide'
import { translate } from '@ember-joinery/primitives/i18n'
import { part } from '@ember-joinery/primitives/part'
import Icon from './icon.gts'
import Spinner from './spinner.gts'
import { messages } from '../messages.ts'

/** Where a pull is: at rest, under the threshold, past it, or in a refresh. */
export type PullToRefreshState = 'idle' | 'pulling' | 'armed' | 'refreshing'

/** How much of the finger's movement the indicator follows. */
const RESISTANCE = 0.5

export interface PullToRefreshSignature {
  Args: {
    /** Called when a pull past the threshold ends, and by `refresh`. It can return a promise. */
    onRefresh?: () => unknown
    /** How far the pull must go, in CSS pixels (after the resistance). Default `64`. */
    threshold?: number
    /** With `window`, the window scrolls the content, not the root. */
    scroll?: 'window'
    /** Another scroll container around the content. The root then does not scroll. */
    scrollElement?: HTMLElement | null
    /** Whether it ignores a pull and `refresh`. Default `false`. */
    disabled?: boolean
    /** What it announces when a refresh starts. Default `Refreshing`. */
    refreshingLabel?: string
    /** What it announces when a refresh ends. Default `Updated`. */
    updatedLabel?: string
    /** Its name, for `PullToRefreshHarness` (`data-test-jn-name`). */
    name?: string
  }
  Blocks: {
    /**
     * The content. It gets `refresh` (an action that starts a refresh), `isRefreshing` and
     * `state`, for a button: a touch gesture alone is not enough.
     */
    default: [{ refresh: () => Promise<void>; isRefreshing: boolean; state: PullToRefreshState }]
    /** Replaces the arrow and the spinner. It gets the state, and the progress from 0 to 1. */
    indicator: [{ state: PullToRefreshState; progress: number }]
  }
  Element: HTMLDivElement
}

/**
 * Refreshes scrolling content when a touch or a pen pulls it down from the top. Joinery's own
 * (shadcn/ui has none).
 *
 *   <PullToRefresh @onRefresh={{this.reload}} class="h-full" as |pull|>
 *     <Button disabled={{pull.isRefreshing}} {{on "click" pull.refresh}}>Refresh</Button>
 *     …
 *   </PullToRefresh>
 *
 * The root has `data-state` and `--jn-pull-distance`. A polite live region announces the start
 * and the end of a refresh. It wraps the content, so it is a wrapper for the harnesses
 * (`data-test-jn-wrapper`), and its elements are styled by `data-jn-pull-to-refresh-*`
 * attributes.
 */
export default class PullToRefresh extends Component<PullToRefreshSignature> {
  @tracked distance = 0
  @tracked refreshing = false
  @tracked announcement = ''

  #root: HTMLElement | undefined
  /** Where the touch went down, while a pull is possible. */
  #startY: number | undefined
  /** The scroll containers it changed, with the `overscroll-behavior-y` each one had. */
  #contained = new Map<HTMLElement, string>()

  root = part<HTMLElement>(() => ({
    on: {
      pointerdown: this.#down,
      pointermove: this.#move,
      pointerup: this.#up,
      pointercancel: this.#cancel,
    },
    element: element => {
      this.#root = element
      this.#contain()
      // Without this, a browser scrolls (and sends `pointercancel`) when the pull starts.
      const hold = (event: TouchEvent): void => {
        const y = event.touches[0]?.clientY ?? 0
        if (this.#startY !== undefined && y > this.#startY && this.#atTop && event.cancelable) {
          event.preventDefault()
        }
      }
      element.addEventListener('touchmove', hold, { passive: false })
      return () => {
        element.removeEventListener('touchmove', hold)
        for (const [scroller, previous] of this.#contained) {
          scroller.style.overscrollBehaviorY = previous
        }
      }
    },
  }))

  get threshold(): number {
    return this.args.threshold ?? 64
  }

  get scrollMode(): 'root' | 'window' | 'element' {
    if (this.args.scrollElement) return 'element'
    return this.args.scroll === 'window' ? 'window' : 'root'
  }

  get state(): PullToRefreshState {
    if (this.refreshing) return 'refreshing'
    if (this.distance <= 0) return 'idle'
    return this.distance >= this.threshold ? 'armed' : 'pulling'
  }

  get progress(): number {
    return Math.min(this.distance / this.threshold, 1)
  }

  get #scroller(): HTMLElement | undefined {
    if (this.args.scrollElement) return this.args.scrollElement
    if (this.args.scroll !== 'window') return this.#root
    return (this.#root?.ownerDocument.scrollingElement as HTMLElement | null) ?? undefined
  }

  get #atTop(): boolean {
    return (this.#scroller?.scrollTop ?? 0) <= 0
  }

  /** Stops the browser's own pull to refresh on a scroll container that is not the root. */
  #contain(): void {
    const scroller = this.#scroller
    if (!scroller || scroller === this.#root || this.#contained.has(scroller)) return
    this.#contained.set(scroller, scroller.style.overscrollBehaviorY)
    scroller.style.overscrollBehaviorY = 'contain'
  }

  #pull(distance: number): void {
    this.distance = distance
    this.#root?.style.setProperty('--jn-pull-distance', `${distance}px`)
  }

  // shortcut: a pull that starts in a nested scroll container also counts, check the event's
  // path when an app needs one inside the content.
  #down = (event: PointerEvent): void => {
    this.#startY = undefined
    if (this.args.disabled || this.refreshing) return
    if (event.pointerType === 'mouse' || !event.isPrimary) return
    this.#contain()
    if (this.#atTop) this.#startY = event.clientY
  }

  #move = (event: PointerEvent): void => {
    if (this.#startY === undefined) return
    this.#pull(Math.max(0, (event.clientY - this.#startY) * RESISTANCE))
  }

  #up = (): void => {
    if (this.#startY === undefined) return
    const armed = this.state === 'armed'
    this.#cancel()
    // A pull has no caller to take a failure of `@onRefresh`, and `refresh` ends the state.
    if (armed) this.refresh().catch(() => {})
  }

  #cancel = (): void => {
    if (this.#startY === undefined) return
    this.#startY = undefined
    this.#pull(0)
  }

  /** Starts a refresh, as a pull does. A failure of `@onRefresh` is the caller's to handle. */
  refresh = async (): Promise<void> => {
    if (this.args.disabled || this.refreshing) return
    this.refreshing = true
    this.#pull(this.threshold)
    this.announcement =
      this.args.refreshingLabel ?? translate(this, messages.pullToRefreshRefreshing)
    let failed = false
    try {
      await this.args.onRefresh?.()
    } catch (error) {
      failed = true
      throw error
    } finally {
      this.#finish(failed)
    }
  }

  #finish(failed: boolean): void {
    // The component can go while the app refreshes.
    if (isDestroying(this) || isDestroyed(this)) return
    this.refreshing = false
    this.#pull(0)
    this.announcement = failed
      ? ''
      : (this.args.updatedLabel ?? translate(this, messages.pullToRefreshUpdated))
  }

  <template>
    <div
      data-jn-pull-to-refresh
      data-state={{this.state}}
      data-scroll={{this.scrollMode}}
      data-disabled={{if @disabled ""}}
      data-test-jn="pull-to-refresh"
      data-test-jn-wrapper
      data-test-jn-name={{@name}}
      ...attributes
      {{this.root}}
    >
      {{! The live region speaks for it, so the indicator is for the eye only. }}
      <div data-jn-pull-to-refresh-indicator aria-hidden="true">
        {{#if (has-block "indicator")}}
          {{yield (hash state=this.state progress=this.progress) to="indicator"}}
        {{else if this.refreshing}}
          <Spinner />
        {{else}}
          <Icon @icon={{ArrowDown}} data-jn-pull-to-refresh-arrow />
        {{/if}}
      </div>
      <div
        data-jn-pull-to-refresh-status
        role="status"
        aria-live="polite"
      >{{this.announcement}}</div>
      {{yield (hash refresh=this.refresh isRefreshing=this.refreshing state=this.state)}}
    </div>
  </template>
}
