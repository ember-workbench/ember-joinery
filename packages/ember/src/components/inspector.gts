import { isBoolean, isNumber, isUndefined } from '@sindresorhus/is'
import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import { on } from '@ember/modifier'
import { htmlSafe, type SafeString } from '@ember/template'
import type { TOC } from '@ember/component/template-only'
import type { WithBoundArgs } from '@glint/template'
import { PanelRight } from 'lucide'
import { controllable } from '@ember-joinery/primitives/controllable-state'
import { idFor } from '@ember-joinery/primitives/id'
import { t } from '@ember-joinery/primitives/i18n'
import { part, type PartModifier } from '@ember-joinery/primitives/part'
import { visuallyHidden } from '@ember-joinery/primitives/visually-hidden'
import Button from './button.gts'
import Icon, { type IconNode } from './icon.gts'
import Sheet from './sheet.gts'
import { messages } from '../messages.ts'
import { savedInCookie } from '../-private/cookie.ts'
import { Provide } from '@ember-joinery/primitives/dom-context'
import {
  ShellToolbarHost,
  ShellToolbarRail,
  ShellToolbarRegion,
  type ShellToolbarMode,
} from './shell-toolbar.gts'

/** The cookie the inspector keeps its open state and its width in. */
export const INSPECTOR_COOKIE_NAME = 'inspector_state'
/** How long the cookie lasts, in seconds: a week, as the sidebar's. */
export const INSPECTOR_COOKIE_MAX_AGE = 60 * 60 * 24 * 7
/** The width in pixels below which an inspector shows its pane in a sheet. */
export const INSPECTOR_COMPACT_BREAKPOINT = 768

/**
 * The layout of an inspector, from its two breakpoints, as Material's window size classes:
 * `compact` (the pane is a sheet from `@compactSide`), `medium` (the pane is a sheet from the
 * inline end) and `expanded` (the pane is beside the content).
 */
export type InspectorLayout = 'compact' | 'medium' | 'expanded'
/** The smallest and the largest width of the pane in pixels, without `@minWidth` and `@maxWidth`. */
export const INSPECTOR_MIN_WIDTH = 240
export const INSPECTOR_MAX_WIDTH = 480

/** How far an arrow key moves the resize handle, in pixels. */
const STEP = 16

/**
 * The layout of an inspector of this width: `compact` below the compact breakpoint, `expanded`
 * from the expanded one, and `medium` between them. The expanded breakpoint is the compact one
 * when it is not given or is less, so there is no medium layout.
 */
function layoutFor(
  width: number,
  compactBreakpoint: number = INSPECTOR_COMPACT_BREAKPOINT,
  expandedBreakpoint: number = compactBreakpoint,
): InspectorLayout {
  if (width < compactBreakpoint) return 'compact'
  return width < expandedBreakpoint ? 'medium' : 'expanded'
}

/** What the cookie holds: the open state, and the width of the pane in pixels. */
export interface InspectorState {
  open?: boolean
  width?: number
}

/**
 * The state that the inspector keeps in its cookie each time the user changes it. An empty
 * object when there is no cookie. Give its values back to the inspector:
 *
 *   const saved = inspectorStateFromCookie()
 *
 *   <Inspector @defaultOpen={{saved.open}} @defaultWidth={{saved.width}} as |inspector|>
 */
export function inspectorStateFromCookie(
  cookieName: string = INSPECTOR_COOKIE_NAME,
  doc: Document | undefined = isUndefined(globalThis.document) ? undefined : document,
): InspectorState {
  const state: InspectorState = {}
  const { open, width } = savedInCookie(cookieName, doc)
  if (isBoolean(open)) state.open = open
  if (isNumber(width) && Number.isFinite(width) && width > 0) state.width = width
  return state
}

export interface InspectorSectionSignature {
  Blocks: { default: [] }
  Element: HTMLElement
}

const Content: TOC<InspectorSectionSignature> = <template>
  <div data-jn-inspector-content ...attributes>{{yield}}</div>
</template>

const Header: TOC<InspectorSectionSignature> = <template>
  <div data-jn-inspector-header ...attributes>{{yield}}</div>
</template>

const Title: TOC<InspectorSectionSignature> = <template>
  <h2 data-jn-inspector-title ...attributes>{{yield}}</h2>
</template>

const Body: TOC<InspectorSectionSignature> = <template>
  <div data-jn-inspector-body ...attributes>{{yield}}</div>
</template>

/** What the pane yields: its optional sections. */
export interface InspectorPaneParts {
  /** A row at the top, for the title and controls. */
  Header: typeof Header
  /** An `<h2>` in the header. */
  Title: typeof Title
  /** The rest of the pane, padded. It scrolls when it does not fit. */
  Body: typeof Body
}

export interface InspectorPaneSignature {
  Args: {
    /** Its name for assistive technology, and the name of the sheet. Default `Inspector`. */
    label?: string
    /**
     * Whether the `<aside>` is a material (`jn-material`, the `sidebar` surface). Default
     * `false`. The sheet of a compact or medium inspector keeps the look of a sheet.
     */
    material?: boolean
    /** @internal Bound by the inspector. */
    inspector: Inspector
  }
  Blocks: { default: [InspectorPaneParts] }
  Element: HTMLElement
}

const materialClass = (material: boolean | undefined): string | undefined =>
  material ? 'jn-material' : undefined

/** The inspector: an `<aside>` after the content, or a sheet in a compact or medium inspector. */
const Pane: TOC<InspectorPaneSignature> = <template>
  {{#if @inspector.isSheet}}
    <Sheet @open={{@inspector.compactOpen}} @onOpenChange={{@inspector.setOpen}} as |sheet|>
      <sheet.Content @side={{@inspector.sheetSide}} data-jn-inspector-pane="sheet" ...attributes>
        <sheet.Header {{visuallyHidden}}>
          <sheet.Title>{{if @label @label (t messages.inspectorLabel)}}</sheet.Title>
        </sheet.Header>
        {{yield (hash Header=Header Title=Title Body=Body)}}
      </sheet.Content>
    </Sheet>
  {{else if @inspector.open}}
    {{#if @inspector.isResizable}}
      <div
        role="separator"
        tabindex="0"
        aria-orientation="vertical"
        aria-label={{t messages.inspectorResize}}
        aria-controls={{@inspector.paneId}}
        aria-valuenow={{@inspector.paneWidth}}
        aria-valuemin={{@inspector.minWidth}}
        aria-valuemax={{@inspector.maxWidth}}
        data-jn-inspector-separator
        {{on "keydown" @inspector.onSeparatorKeyDown}}
        {{! eslint-disable-next-line ember/template-no-pointer-down-event-binding -- A drag starts when the pointer goes down. }}
        {{on "pointerdown" @inspector.onSeparatorPointerDown}}
      ></div>
    {{/if}}
    <aside
      id={{@inspector.paneId}}
      class={{materialClass @material}}
      data-material="sidebar"
      aria-label={{if @label @label (t messages.inspectorLabel)}}
      style={{@inspector.paneStyle}}
      data-jn-inspector-pane="inline"
      ...attributes
      {{@inspector.pane}}
    >
      {{yield (hash Header=Header Title=Title Body=Body)}}
    </aside>
  {{/if}}
</template>

export interface InspectorTriggerSignature {
  Args: {
    /** Its name for assistive technology. Default `Toggle Inspector`. */
    label?: string
    /** Its icon: one from `lucide`. Default `PanelRight`. */
    icon?: IconNode
    /** @internal Bound by the inspector. */
    inspector: Inspector
  }
  /** A ghost, small icon Button. */
  Element: HTMLButtonElement | HTMLAnchorElement
}

/** A button that opens and closes the pane. */
const Trigger: TOC<InspectorTriggerSignature> = <template>
  <Button
    @variant="ghost"
    @size="icon-sm"
    type="button"
    aria-expanded={{if @inspector.open "true" "false"}}
    aria-controls={{unless @inspector.isSheet @inspector.paneId}}
    aria-haspopup={{if @inspector.isSheet "dialog"}}
    data-jn-inspector-trigger
    ...attributes
    {{on "click" @inspector.toggle}}
  >
    <Icon @icon={{if @icon @icon PanelRight}} class="jn-rtl-flip" />
    <span {{visuallyHidden}}>{{if @label @label (t messages.inspectorToggle)}}</span>
  </Button>
</template>

/** What an inspector yields: its parts and its state. */
export interface InspectorParts {
  /** The content that it inspects. */
  Content: typeof Content
  /** The inspector's pane: an `<aside>` named `Inspector`, or a sheet. */
  Pane: WithBoundArgs<typeof Pane, 'inspector'>
  /** A button that opens and closes the pane. */
  Trigger: WithBoundArgs<typeof Trigger, 'inspector'>
  /** Whether the pane is open: the sheet, in a compact or medium inspector. */
  open: boolean
  /** Opens (`true`) or closes (`false`) the pane. */
  setOpen: (open: boolean) => void
  /** Opens the pane if it is closed, and closes it if it is open. */
  toggle: () => void
  /** The layout from the two breakpoints: `compact`, `medium` or `expanded`. */
  layout: InspectorLayout
  /** Whether the inspector is narrower than `@compactBreakpoint`, so the pane is a sheet. */
  isCompact: boolean
  /**
   * The rail at the right, with `@toolbar` (see it): its block goes at the top of the rail,
   * over the page's `<ShellToolbarItems>`. It renders nothing when the app has no rail.
   */
  Toolbar: WithBoundArgs<typeof ShellToolbarRegion, 'host'>
  /** Whether the app has a rail (this one's or a shell's around it), for a control in `Toolbar`. */
  hasToolbar: boolean
}

export interface InspectorSignature {
  Args: {
    /** Whether the pane is open, controlled. */
    open?: boolean
    /** Whether the pane is open at the start, uncontrolled. Default `true`. */
    defaultOpen?: boolean
    /** Called with each change of the pane beside the content. The sheet has its own state. */
    onOpenChange?: (open: boolean) => void
    /** The pane's first width in pixels. Default: `--inspector-width`, 18rem. */
    defaultWidth?: number
    /** The pane's smallest width in pixels. Default 240. */
    minWidth?: number
    /** The pane's largest width in pixels. Default 480. */
    maxWidth?: number
    /** Whether a `role="separator"` before the pane resizes it. Default `false`. */
    resizable?: boolean
    /** The width in pixels below which the pane is a sheet from `@compactSide`. Default 768. */
    compactBreakpoint?: number
    /**
     * The width in pixels from which the pane is beside the content. From `@compactBreakpoint`
     * to this width, the layout is `medium`: the pane is a sheet from the inline end. Default
     * `@compactBreakpoint`, so an inspector has no medium layout.
     */
    expandedBreakpoint?: number
    /** Called with the layout after the first measure, and then with each new layout. */
    onLayoutChange?: (layout: InspectorLayout) => void
    /** The edge the sheet of a compact inspector comes from. Default `bottom`. */
    compactSide?: 'bottom' | 'right'
    /** A key that toggles the pane with Ctrl+Alt (⌘⌥ on a Mac), such as `i`. Default `false`. */
    keyboardShortcut?: string | false
    /**
     * The cookie for the open state and the width. Default `inspector_state`; `false` keeps no
     * cookie. Read it with `inspectorStateFromCookie()`.
     */
    cookieName?: string | false
    /** Its name, for `InspectorHarness` (`data-test-jn-name`). */
    name?: string
    /**
     * When it renders the rail at the right: `auto` on a screen with a system rail (the iPhone
     * Duo outer screen, in portrait), `on` always, `off` (default) never. Its container sizes
     * it, so only the app knows if it is the app's frame: set `auto` when it is.
     */
    toolbar?: ShellToolbarMode
  }
  Blocks: { default: [InspectorParts] }
  Element: HTMLDivElement
}

/**
 * A pane after the content it inspects, which is a sheet when there is no room. Joinery's own
 * (shadcn/ui has no inspector), after SwiftUI's `.inspector(isPresented:)`. With
 * `@expandedBreakpoint`, a medium inspector shows the pane in a sheet from the inline end, as
 * Material's side sheet; a compact one shows it from `@compactSide`.
 *
 *   <Inspector as |inspector|>
 *     <inspector.Content><inspector.Trigger /> …</inspector.Content>
 *     <inspector.Pane as |pane|>
 *       <pane.Header><pane.Title>Details</pane.Title></pane.Header>
 *       <pane.Body>…</pane.Body>
 *     </inspector.Pane>
 *   </Inspector>
 *
 * It wraps the app, so it is a wrapper for the harnesses (`data-test-jn-wrapper`), and its
 * elements are styled by `data-jn-inspector-*` attributes. `--inspector-width` (18rem) is the
 * width of the pane.
 */
export default class Inspector extends Component<InspectorSignature> {
  toolbar = new ShellToolbarHost(this, () => this.args.toolbar ?? 'off')

  openState = controllable(this, 'open', true)

  /** Whether the sheet of a compact or medium inspector is open. */
  @tracked compactOpen = false

  /** The inspector's own width in CSS pixels. Infinity before the first measure. */
  @tracked rootWidth = Infinity

  /** The pane's width in pixels, after the user resized it or the handle measured it. */
  @tracked width: number | undefined

  #root: HTMLElement | undefined
  #pane: HTMLElement | undefined

  /** The last layout that the inspector gave `@onLayoutChange`: none before its first measure. */
  #layout: InspectorLayout | undefined

  /** The layout from the inspector's width and its two breakpoints. */
  get layout(): InspectorLayout {
    return layoutFor(this.rootWidth, this.args.compactBreakpoint, this.args.expandedBreakpoint)
  }

  get isCompact(): boolean {
    return this.layout === 'compact'
  }

  /** @internal Whether the pane is a sheet: in a compact or a medium inspector. */
  get isSheet(): boolean {
    return this.layout !== 'expanded'
  }

  get open(): boolean {
    return this.isSheet ? this.compactOpen : this.openState.value
  }

  get compactSide(): 'bottom' | 'right' {
    return this.args.compactSide ?? 'bottom'
  }

  /** @internal The edge the sheet comes from: `@compactSide`, or the inline end when medium. */
  get sheetSide(): 'bottom' | 'right' {
    return this.isCompact ? this.compactSide : 'right'
  }

  get isResizable(): boolean {
    return this.args.resizable === true
  }

  get minWidth(): number {
    return this.args.minWidth ?? INSPECTOR_MIN_WIDTH
  }

  get maxWidth(): number {
    return this.args.maxWidth ?? INSPECTOR_MAX_WIDTH
  }

  get paneId(): string {
    return idFor(this, 'pane')
  }

  /** The pane's width in pixels, in its limits. `undefined` while `--inspector-width` sets it. */
  get paneWidth(): number | undefined {
    const width = this.width ?? this.args.defaultWidth
    return isUndefined(width) ? undefined : this.#clamp(width)
  }

  /** The pane's width and limits. A caller's `style` on the pane replaces them. */
  get paneStyle(): SafeString | undefined {
    const { minWidth, maxWidth } = this.args
    const rules = [
      isUndefined(this.paneWidth) ? '' : `--inspector-width: ${this.paneWidth}px`,
      isUndefined(minWidth) ? '' : `min-width: ${Number(minWidth)}px`,
      isUndefined(maxWidth) ? '' : `max-width: ${Number(maxWidth)}px`,
    ].filter(Boolean)
    return rules.length ? htmlSafe(rules.join('; ')) : undefined
  }

  #clamp(width: number): number {
    return Math.round(Math.min(Math.max(Number(width), this.minWidth), this.maxWidth))
  }

  setOpen = (open: boolean): void => {
    if (this.isSheet) {
      this.compactOpen = open
      return
    }
    // The pane goes from the page when it closes, so focus in it goes to the trigger first.
    if (!open && this.#pane?.contains(this.#root?.ownerDocument.activeElement ?? null)) {
      this.#root?.querySelector<HTMLElement>('[data-jn-inspector-trigger]')?.focus()
    }
    this.openState.set(open)
    this.#save()
  }

  toggle = (): void => this.setOpen(!this.open)

  #save(): void {
    const name = this.args.cookieName ?? INSPECTOR_COOKIE_NAME
    const doc = this.#root?.ownerDocument
    if (name === false || !doc) return
    const state: InspectorState = { open: this.openState.value, width: this.paneWidth }
    const value = encodeURIComponent(JSON.stringify(state))
    doc.cookie = `${name}=${value}; path=/; max-age=${INSPECTOR_COOKIE_MAX_AGE}`
  }

  #isRtl(element: Element): boolean {
    return getComputedStyle(element).direction === 'rtl'
  }

  /** The width a key on the resize handle asks for, or `undefined` for another key. */
  #widthFor(key: string, from: number, wider: string): number | undefined {
    if (key === 'Home') return this.minWidth
    if (key === 'End') return this.maxWidth
    if (key !== 'ArrowLeft' && key !== 'ArrowRight') return undefined
    return from + (key === wider ? STEP : -STEP)
  }

  /** The arrow keys, Home and End on the resize handle. The pane is at the inline end. */
  onSeparatorKeyDown = (event: KeyboardEvent): void => {
    const from = this.paneWidth ?? this.#pane?.offsetWidth ?? this.minWidth
    const wider = this.#isRtl(event.currentTarget as Element) ? 'ArrowRight' : 'ArrowLeft'
    const width = this.#widthFor(event.key, from, wider)
    if (width === undefined) return
    event.preventDefault()
    this.width = this.#clamp(width)
    this.#save()
  }

  /** A drag on the resize handle, with a touch, a pen or the main button of a mouse. */
  onSeparatorPointerDown = (event: PointerEvent): void => {
    if (event.button !== 0) return
    const handle = event.currentTarget as HTMLElement
    const from = this.#pane?.offsetWidth ?? this.minWidth
    const sign = this.#isRtl(handle) ? 1 : -1
    const move = (moved: PointerEvent) => {
      this.width = this.#clamp(from + sign * (moved.clientX - event.clientX))
    }
    const end = () => {
      handle.removeEventListener('pointermove', move)
      handle.removeEventListener('pointerup', end)
      handle.removeEventListener('pointercancel', end)
      this.#save()
    }
    event.preventDefault()
    handle.setPointerCapture(event.pointerId)
    handle.addEventListener('pointermove', move)
    handle.addEventListener('pointerup', end)
    handle.addEventListener('pointercancel', end)
  }

  /** @internal Measures the root (not the window), and hears the keyboard shortcut. */
  setup: PartModifier = part(() => ({
    element: element => {
      this.#root = element
      const measure = () => {
        if (this.isDestroying) return
        if (element.offsetWidth !== this.rootWidth) this.rootWidth = element.offsetWidth
        const layout = this.layout
        if (layout === this.#layout) return
        this.#layout = layout
        this.args.onLayoutChange?.(layout)
      }
      // Not during this render, which has read the width already.
      queueMicrotask(measure)
      const observer = new ResizeObserver(measure)
      observer.observe(element)
      const view = element.ownerDocument.defaultView
      const onKeyDown = (event: KeyboardEvent) => {
        const key = this.args.keyboardShortcut
        if (!key || !event.altKey || !(event.metaKey || event.ctrlKey)) return
        // With Alt, a Mac gives another character as the key: the code still names the letter.
        if (event.key.toLowerCase() !== key && event.code !== `Key${key.toUpperCase()}`) return
        event.preventDefault()
        this.toggle()
      }
      view?.addEventListener('keydown', onKeyDown)
      return () => {
        observer.disconnect()
        view?.removeEventListener('keydown', onKeyDown)
      }
    },
  }))

  /** @internal Keeps the `<aside>`, and gives the resize handle its first value. */
  pane: PartModifier = part(() => ({
    element: element => {
      this.#pane = element
      if (this.isResizable && isUndefined(this.paneWidth)) {
        // Not during this render, which has read the width already.
        queueMicrotask(() => {
          if (!this.isDestroying && element.isConnected) this.width ??= element.offsetWidth
        })
      }
      return () => {
        this.#pane = undefined
      }
    },
  }))

  <template>
    <div
      data-jn-inspector
      data-state={{if this.open "open" "closed"}}
      data-layout={{this.layout}}
      data-compact={{if this.isCompact ""}}
      data-test-jn="inspector"
      data-test-jn-wrapper
      data-test-jn-name={{@name}}
      ...attributes
      {{this.setup}}
    >
      {{this.toolbar.marker}}
      <Provide @data={{this.toolbar}} @key={{ShellToolbarHost}} @element={{false}}>
        {{yield
          (hash
            Content=Content
            Pane=(component Pane inspector=this)
            Trigger=(component Trigger inspector=this)
            open=this.open
            setOpen=this.setOpen
            toggle=this.toggle
            layout=this.layout
            isCompact=this.isCompact
            Toolbar=(component ShellToolbarRegion host=this.toolbar)
            hasToolbar=this.toolbar.hasToolbar
          )
        }}
      </Provide>
      {{#if this.toolbar.renders}}<ShellToolbarRail @host={{this.toolbar}} />{{/if}}
    </div>
  </template>
}
