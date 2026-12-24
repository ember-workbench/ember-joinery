import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import { registerDestructor } from '@ember/destroyable'
import type Owner from '@ember/owner'
import type { TOC } from '@ember/component/template-only'
import { As, type TagName } from '@ember-joinery/primitives/as'

/**
 * How the bar is laid out, as a macOS window toolbar is: `unified` is one row 3.25rem tall,
 * `unified-compact` is one row 2.375rem tall, and `expanded` has a toolbar row under the title.
 */
export type TitleBarVariant = 'unified' | 'unified-compact' | 'expanded'

/**
 * Where the window has its own controls: `start` keeps room for the macOS traffic lights, and
 * `overlay` puts the bar in the title bar area of an installed desktop PWA.
 */
export type TitleBarControls = 'none' | 'start' | 'overlay'

/** What the bar draws where content scrolls under it: a line, a fade, or nothing. */
export type TitleBarScrollEdge = 'hard' | 'soft' | 'none'

export interface TitleBarTitleSignature {
  Args: {
    /** The tag to render instead of `h1`: `h2` for a window inside a page. */
    as?: TagName
    /** A second line under the title, such as `3 messages`. */
    subtitle?: string
  }
  Blocks: { default: [] }
  Element: HTMLElement
}

const Title: TOC<TitleBarTitleSignature> = <template>
  <div data-jn-title-bar-heading>
    <As @as={{if @as @as "h1"}} data-jn-title-bar-title ...attributes>{{yield}}</As>
    {{#if @subtitle}}
      <p data-jn-title-bar-subtitle>{{@subtitle}}</p>
    {{/if}}
  </div>
</template>

export interface TitleBarTrafficLightsSignature {
  Element: HTMLSpanElement
}

/**
 * Three decorative circles in the place of the macOS window controls. Use it only for a mock
 * window in a document or a marketing page. A real app uses the native controls: keep room for
 * them with `@controls`.
 */
const TrafficLights: TOC<TitleBarTrafficLightsSignature> = <template>
  <span aria-hidden="true" data-jn-title-bar-traffic-lights ...attributes><span
      data-light="close"
    ></span><span data-light="minimize"></span><span data-light="zoom"></span></span>
</template>

export interface TitleBarPartSignature {
  Blocks: { default: [] }
  Element: HTMLDivElement
}

const Leading: TOC<TitleBarPartSignature> = <template>
  <div data-jn-title-bar-leading ...attributes>{{yield}}</div>
</template>

const Center: TOC<TitleBarPartSignature> = <template>
  <div data-jn-title-bar-center ...attributes>{{yield}}</div>
</template>

const Trailing: TOC<TitleBarPartSignature> = <template>
  <div data-jn-title-bar-trailing ...attributes>{{yield}}</div>
</template>

const ToolbarRow: TOC<TitleBarPartSignature> = <template>
  <div data-jn-title-bar-toolbar ...attributes>{{yield}}</div>
</template>

/** What a title bar yields: its parts. Mark a part `data-no-drag` to take it from the drag region. */
export interface TitleBarParts {
  /** The inline start: a sidebar toggle, back and forward. */
  Leading: typeof Leading
  /** The window's title: an `<h1>`, or `@as`. `@subtitle` adds a second line. */
  Title: typeof Title
  /** The middle: the window's main controls, or the tabs of a settings window. */
  Center: typeof Leading
  /** The inline end: search, share, an inspector toggle. */
  Trailing: typeof Leading
  /** A row of its own under the title row, for the `expanded` variant. Put a `<Toolbar>` in it. */
  Toolbar: typeof Leading
  /** Decorative window controls for a mock window. A real app uses the native controls. */
  TrafficLights: typeof TrafficLights
}

export interface TitleBarSignature {
  Args: {
    /** Default `unified`: one row, 3.25rem. `unified-compact`: 2.375rem. `expanded`: two rows. */
    variant?: TitleBarVariant
    /**
     * Default `none`. `start` pads the inline start by `--jn-window-controls-inset` (78px when
     * the app sets none), for the macOS traffic lights. `overlay` places and sizes the bar with
     * the `--jn-titlebar-*` tokens, for the Window Controls Overlay of an installed desktop PWA.
     */
    controls?: TitleBarControls
    /**
     * Whether the bar moves the window when the user drags it (`app-region: drag`). Default
     * `true`. Its controls, and each part marked `data-no-drag`, do not. A browser tab ignores it.
     */
    draggable?: boolean
    /**
     * Forces the inactive look (`true`) or the active look (`false`). When you do not set it,
     * the bar is inactive while the window has no focus.
     */
    inactive?: boolean
    /** What it draws where content scrolls under it. Default `hard`, a line. */
    scrollEdge?: TitleBarScrollEdge
    /** Its name, for `TitleBarHarness` (`data-test-jn-name`). */
    name?: string
  }
  Blocks: { default: [TitleBarParts] }
  Element: HTMLElement
}

const edge = (value: TitleBarScrollEdge | undefined): string | undefined =>
  value === 'none' ? undefined : (value ?? 'hard')

const isFalse = (value: unknown): boolean => value === false

/**
 * The bar at the top of a window: the macOS window toolbar, in the web's terms. Joinery's own
 * (shadcn/ui has none). It is for a macOS style application shell, for a desktop PWA with the
 * Window Controls Overlay, and for an Electron or Tauri app with a hidden native title bar.
 *
 *   <TitleBar @controls="start" as |bar|>
 *     <bar.Leading><Button @variant="ghost" @size="icon-sm" aria-label="Back">…</Button></bar.Leading>
 *     <bar.Title @subtitle="3 messages">Inbox</bar.Title>
 *     <bar.Trailing><Input type="search" aria-label="Search" /></bar.Trailing>
 *   </TitleBar>
 *
 * The bar is a drag region, a material (`bar`), and it keeps clear of `--jn-safe-top`.
 * `--title-bar-height` sets the height of its row. It wraps the app's controls, so it is a
 * wrapper for the harnesses (`data-test-jn-wrapper`): a part of a component around it, such as
 * a tab list or a sidebar trigger, still belongs to that component.
 */
export default class TitleBar extends Component<TitleBarSignature> {
  // No document on a server: the bar renders active there.
  @tracked windowInactive = (globalThis.document as Document | undefined)?.hasFocus() === false

  constructor(owner: Owner, args: TitleBarSignature['Args']) {
    super(owner, args)
    const view = globalThis.window as Window | undefined
    if (!view) return
    const blur = () => (this.windowInactive = true)
    const focus = () => (this.windowInactive = false)
    view.addEventListener('blur', blur)
    view.addEventListener('focus', focus)
    registerDestructor(this, () => {
      view.removeEventListener('blur', blur)
      view.removeEventListener('focus', focus)
    })
  }

  get inactive(): boolean {
    return this.args.inactive ?? this.windowInactive
  }

  <template>
    <header
      class="jn-material"
      data-material="bar"
      data-scroll-edge={{edge @scrollEdge}}
      data-jn-title-bar
      data-variant={{if @variant @variant "unified"}}
      data-controls={{if @controls @controls "none"}}
      data-draggable={{unless (isFalse @draggable) ""}}
      data-inactive={{if this.inactive ""}}
      data-test-jn="title-bar"
      data-test-jn-wrapper
      data-test-jn-name={{@name}}
      ...attributes
    >{{yield
        (hash
          Leading=Leading
          Title=Title
          Center=Center
          Trailing=Trailing
          Toolbar=ToolbarRow
          TrafficLights=TrafficLights
        )
      }}</header>
  </template>
}
