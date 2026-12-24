import { hash } from '@ember/helper'
import type { TOC } from '@ember/component/template-only'

export interface StatusBarItemSignature {
  Args: {
    /**
     * Whether assistive technology announces a change of its text (`role="status"`, a polite
     * live region), for a message such as "Saved". Default `false`.
     */
    live?: boolean
  }
  Blocks: { default: [] }
  Element: HTMLDivElement
}

const Item: TOC<StatusBarItemSignature> = <template>
  <div role={{if @live "status"}} data-jn-status-bar-item ...attributes>{{yield}}</div>
</template>

export interface StatusBarPartSignature {
  Blocks: { default: [] }
  Element: HTMLDivElement
}

const Leading: TOC<StatusBarPartSignature> = <template>
  <div data-jn-status-bar-leading ...attributes>{{yield}}</div>
</template>

const Center: TOC<StatusBarPartSignature> = <template>
  <div data-jn-status-bar-center ...attributes>{{yield}}</div>
</template>

const Trailing: TOC<StatusBarPartSignature> = <template>
  <div data-jn-status-bar-trailing ...attributes>{{yield}}</div>
</template>

/** What a status bar yields: its parts. */
export interface StatusBarParts {
  /** The inline start: the state of the document. */
  Leading: typeof Leading
  /** The middle. */
  Center: typeof Leading
  /** The inline end: the position, the encoding, a zoom control. */
  Trailing: typeof Leading
  /** One piece of status. `@live={{true}}` makes it a polite live region. */
  Item: typeof Item
}

export interface StatusBarSignature {
  Args: {
    /** Its name, for `StatusBarHarness` (`data-test-jn-name`). */
    name?: string
  }
  Blocks: { default: [StatusBarParts] }
  Element: HTMLElement
}

/**
 * The bar at the bottom of a window: 1.5rem tall, with small muted text. Joinery's own
 * (shadcn/ui has none).
 *
 *   <StatusBar as |bar|>
 *     <bar.Leading><bar.Item @live={{true}}>Saved</bar.Item></bar.Leading>
 *     <bar.Trailing><bar.Item>Line 12</bar.Item></bar.Trailing>
 *   </StatusBar>
 *
 * It is a material (`bar`) with its line at the top, and it keeps clear of `--jn-safe-bottom`.
 * `--status-bar-height` sets its height. Change its edge with the `data-scroll-edge` attribute
 * (`soft`, or `none`). It wraps the app's controls, so it is a wrapper for the harnesses
 * (`data-test-jn-wrapper`).
 */
const StatusBar: TOC<StatusBarSignature> = <template>
  <footer
    class="jn-material"
    data-material="bar"
    data-scroll-edge="hard"
    data-scroll-edge-side="top"
    data-jn-status-bar
    data-test-jn="status-bar"
    data-test-jn-wrapper
    data-test-jn-name={{@name}}
    ...attributes
  >{{yield (hash Leading=Leading Center=Center Trailing=Trailing Item=Item)}}</footer>
</template>

export default StatusBar
