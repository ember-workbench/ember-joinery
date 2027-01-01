import { isNumber, isUndefined } from '@sindresorhus/is'
import Component from '@glimmer/component'
import { cached, tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import type { WithBoundArgs } from '@glint/template'
import { ChevronLeft, PanelLeft } from 'lucide'
import { As, type TagName } from '@ember-joinery/primitives/as'
import { controllable } from '@ember-joinery/primitives/controllable-state'
import { idFor } from '@ember-joinery/primitives/id'
import { t } from '@ember-joinery/primitives/i18n'
import { part, type PartModifier, type PartSpec } from '@ember-joinery/primitives/part'
import {
  ResizableGroup,
  type ResizableLayoutMap,
  type ResizableLayoutMeta,
} from '@ember-joinery/primitives/resizable'
import { visuallyHidden } from '@ember-joinery/primitives/visually-hidden'
import Button from './button.gts'
import Icon, { type IconNode } from './icon.gts'
import { messages } from '../messages.ts'
import { savedInCookie } from '../-private/cookie.ts'
import { Provide } from '@ember-joinery/primitives/dom-context'
import {
  ShellToolbarHost,
  ShellToolbarRail,
  ShellToolbarRegion,
  type ShellToolbarMode,
} from './shell-toolbar.gts'

/** The cookie the split view keeps its visibility and its column widths in. */
export const SPLIT_VIEW_COOKIE_NAME = 'split_view_state'
/** How long the cookie lasts, in seconds: a week, as the sidebar's. */
export const SPLIT_VIEW_COOKIE_MAX_AGE = 60 * 60 * 24 * 7
/** The width in pixels below which a split view shows one column at a time. */
export const SPLIT_VIEW_COMPACT_BREAKPOINT = 768

/** Which columns a wide view shows, as SwiftUI's `NavigationSplitViewVisibility`. */
export type SplitViewVisibility = 'all' | 'double-column' | 'detail-only'

/** A column of a split view. */
export type SplitViewColumn = 'sidebar' | 'content' | 'detail'

/** How the sidebar shows in a view that is too narrow for its columns side by side. */
export type SplitViewMode = 'tile' | 'overlay' | 'displace'

/**
 * The layout of a split view, from its two breakpoints, as Material's window size classes:
 * `compact` (one column at a time), `medium` (too narrow for the columns side by side, so the
 * sidebar shows as `@mode` says) and `expanded`.
 */
export type SplitViewLayout = 'compact' | 'medium' | 'expanded'

/**
 * How a compact view shows its sidebar: `stack` (the sidebar is the first column of the stack)
 * or `overlay` (the stack starts after the sidebar, and the toggle shows the sidebar over it).
 */
export type SplitViewCompactMode = 'stack' | 'overlay'

/** What the cookie holds: the visibility, and the widths of the leading columns in pixels. */
export interface SplitViewState {
  visibility?: SplitViewVisibility
  sidebar?: number
  content?: number
}

const VISIBILITIES: readonly unknown[] = ['all', 'double-column', 'detail-only']

/** The widths of the leading columns in pixels, and the width the detail needs. */
const WIDTHS = {
  sidebar: { min: 180, default: 256, max: 400 },
  content: { min: 240, default: 320, max: 480 },
  detail: { min: 320 },
} as const

const isWidth = (value: unknown): value is number =>
  isNumber(value) && Number.isFinite(value) && value > 0

/**
 * The state that the split view keeps in its cookie each time the user changes it. An empty
 * object when there is no cookie. Give its values back to the view:
 *
 *   const saved = splitViewStateFromCookie()
 *
 *   <SplitView @defaultVisibility={{saved.visibility}} as |view|>
 *     <view.Sidebar @defaultWidth={{saved.sidebar}}>…</view.Sidebar>
 */
export function splitViewStateFromCookie(
  cookieName: string = SPLIT_VIEW_COOKIE_NAME,
  doc: Document | undefined = isUndefined(globalThis.document) ? undefined : document,
): SplitViewState {
  const state: SplitViewState = {}
  const { visibility, sidebar, content } = savedInCookie(cookieName, doc)
  if (VISIBILITIES.includes(visibility)) state.visibility = visibility as SplitViewVisibility
  if (isWidth(sidebar)) state.sidebar = sidebar
  if (isWidth(content)) state.content = content
  return state
}

/**
 * The layout of a view of this width: `compact` below the compact breakpoint, `expanded` from
 * the expanded one, and `medium` between them. The expanded breakpoint is the compact one when
 * it is not given or is less, so there is no medium layout.
 */
function layoutFor(
  width: number,
  compactBreakpoint: number = SPLIT_VIEW_COMPACT_BREAKPOINT,
  expandedBreakpoint: number = compactBreakpoint,
): SplitViewLayout {
  if (width < compactBreakpoint) return 'compact'
  return width < expandedBreakpoint ? 'medium' : 'expanded'
}

const materialClass = (material: boolean | undefined): string | undefined =>
  material ? 'jn-material' : undefined

const isSidebar = (column: SplitViewColumn): boolean => column === 'sidebar'

const or = (value: number | undefined, fallback: number): number => value ?? fallback

interface NeedSignature {
  Args: { view: SplitView; column: 'sidebar' | 'content'; width: number }
}

/**
 * Tells the view the width that a leading column needs. When the app stops rendering the
 * column, it tells the view that the column needs no width, so the view has no such column.
 */
class Need extends Component<NeedSignature> {
  willDestroy(): void {
    super.willDestroy()
    this.args.view.note(this.args.column, 0)
  }

  <template>{{@view.note @column @width}}</template>
}

export interface SplitViewLeadingSignature {
  Args: {
    /** Its name for assistive technology. Default `Sidebar`, or `Content` for the middle column. */
    label?: string
    /** Its smallest width in pixels. Default 180 for the sidebar, 240 for the content. */
    minWidth?: number
    /** Its first width in pixels. Default 256 for the sidebar, 320 for the content. */
    defaultWidth?: number
    /** Its largest width in pixels. Default 400 for the sidebar, 480 for the content. */
    maxWidth?: number
    /** Whether it is a material (`jn-material`, the `sidebar` surface). Default `false`. */
    material?: boolean
    /** The tag to render. Default `section`. */
    as?: TagName
    /** @internal Bound by the view. */
    view: SplitView
    /** @internal Bound by the view. */
    column: 'sidebar' | 'content'
  }
  Blocks: {
    /** What the column holds. It scrolls when it does not fit. */
    default: []
  }
  Element: HTMLElement
}

/** The sidebar over the detail. */
const FloatingColumn: TOC<SplitViewLeadingSignature> = <template>
  <As
    @as={{if @as @as "section"}}
    id={{@view.columnId @column}}
    class={{materialClass @material}}
    data-material="sidebar"
    data-material-blending={{if (isSidebar @column) "behind-window"}}
    aria-label={{if @label @label (t (columnLabel @column))}}
    tabindex="-1"
    data-jn-split-view-column={{@column}}
    data-floating
    ...attributes
    {{@view.floating}}
  ><div tabindex="0" data-jn-split-view-scroller>{{yield}}</div></As>
</template>

/** A leading column in the resizable group, and its separator. */
const TiledColumn: TOC<SplitViewLeadingSignature> = <template>
  {{#let (widthsOf @column) as |widths|}}
    <As
      @as={{if @as @as "section"}}
      class={{materialClass @material}}
      data-material="sidebar"
      data-material-blending={{if (isSidebar @column) "behind-window"}}
      aria-label={{if @label @label (t (columnLabel @column))}}
      data-jn-split-view-column={{@column}}
      ...attributes
      {{@view.group.panel
        id=(@view.columnId @column)
        defaultSize=(@view.widthOf @column (or @defaultWidth widths.default))
        minSize=(or @minWidth widths.min)
        maxSize=(or @maxWidth widths.max)
        groupResizeBehavior="preserve-pixel-size"
      }}
    ><div tabindex="0" data-jn-split-view-scroller>{{yield}}</div></As>
    <div
      aria-label={{t (resizeLabel @column)}}
      data-jn-split-view-separator
      {{@view.group.handle}}
    ></div>
  {{/let}}
</template>

/**
 * A leading column: the sidebar or the content. A tiled column is a panel of the view's
 * resizable group, followed by its separator. An overlaid sidebar is not a panel, so the other
 * columns keep their shares.
 */
const Leading: TOC<SplitViewLeadingSignature> = <template>
  {{#let (widthsOf @column) as |widths|}}
    <Need @view={{@view}} @column={{@column}} @width={{or @defaultWidth widths.default}} />
    {{#if (@view.shows @column)}}
      {{#if (@view.floats @column)}}
        <FloatingColumn
          @as={{@as}}
          @label={{@label}}
          @material={{@material}}
          @view={{@view}}
          @column={{@column}}
          ...attributes
        >{{yield}}</FloatingColumn>
      {{else}}
        <TiledColumn
          @as={{@as}}
          @label={{@label}}
          @material={{@material}}
          @defaultWidth={{@defaultWidth}}
          @minWidth={{@minWidth}}
          @maxWidth={{@maxWidth}}
          @view={{@view}}
          @column={{@column}}
          ...attributes
        >{{yield}}</TiledColumn>
      {{/if}}
    {{/if}}
  {{/let}}
</template>

export interface SplitViewDetailSignature {
  Args: {
    /** Its name for assistive technology. Default `Detail`. */
    label?: string
    /**
     * The width in pixels that it needs. A view narrower than this plus the default widths of
     * the leading columns shows its sidebar as `@mode` says. Default 320.
     */
    minWidth?: number
    /** Whether it is a material (`jn-material`, the `sidebar` surface). Default `false`. */
    material?: boolean
    /** The tag to render. Default `section`. */
    as?: TagName
    /** @internal Bound by the view. */
    view: SplitView
  }
  Blocks: {
    /** The main content. It scrolls when it does not fit. */
    default: []
  }
  Element: HTMLElement
}

const Detail: TOC<SplitViewDetailSignature> = <template>
  {{@view.note "detail" (or @minWidth WIDTHS.detail.min)}}
  <As
    @as={{if @as @as "section"}}
    class={{materialClass @material}}
    data-material="sidebar"
    aria-label={{if @label @label (t messages.splitViewDetailLabel)}}
    data-jn-split-view-column="detail"
    ...attributes
    {{@view.group.panel id=(@view.columnId "detail")}}
  ><div tabindex="0" data-jn-split-view-scroller>{{yield}}</div></As>
</template>

export interface SplitViewButtonSignature {
  Args: {
    /** Its name for assistive technology. Default `Toggle Sidebar`, or `Back`. */
    label?: string
    /** Its icon: one from `lucide`. Default `PanelLeft`, or `ChevronLeft`. */
    icon?: IconNode
    /** @internal Bound by the view. */
    view: SplitView
  }
  /** A ghost, small icon Button. */
  Element: HTMLButtonElement | HTMLAnchorElement
}

/**
 * A button that hides and shows the sidebar. A compact view renders it only with
 * `@compactMode="overlay"`, where it shows the sidebar over the column that shows.
 */
const SidebarToggle: TOC<SplitViewButtonSignature> = <template>
  {{#if @view.hasSidebarToggle}}
    <Button
      @variant="ghost"
      @size="icon-sm"
      type="button"
      aria-expanded={{if @view.isSidebarShown "true" "false"}}
      aria-controls={{@view.columnId "sidebar"}}
      data-jn-split-view-toggle
      ...attributes
      {{on "click" @view.toggleSidebar}}
    >
      <Icon @icon={{if @icon @icon PanelLeft}} class="jn-rtl-flip" />
      <span {{visuallyHidden}}>{{if @label @label (t messages.splitViewToggleSidebar)}}</span>
    </Button>
  {{/if}}
</template>

/** A button that goes to the column before. Only a compact view past its first column renders it. */
const BackButton: TOC<SplitViewButtonSignature> = <template>
  {{#if @view.canGoBack}}
    <Button
      @variant="ghost"
      @size="icon-sm"
      type="button"
      data-jn-split-view-back
      ...attributes
      {{on "click" @view.back}}
    >
      <Icon @icon={{if @icon @icon ChevronLeft}} class="jn-rtl-flip" />
      <span {{visuallyHidden}}>{{if @label @label (t messages.splitViewBack)}}</span>
    </Button>
  {{/if}}
</template>

function widthsOf(column: 'sidebar' | 'content') {
  return WIDTHS[column]
}

function columnLabel(column: 'sidebar' | 'content') {
  return column === 'sidebar' ? messages.splitViewSidebarLabel : messages.splitViewContentLabel
}

function resizeLabel(column: 'sidebar' | 'content') {
  return column === 'sidebar' ? messages.splitViewResizeSidebar : messages.splitViewResizeContent
}

const isFalse = (value: unknown): boolean => value === false

const isOverlaid = (layout: string | undefined): boolean => layout === 'overlaid'

/** What a split view yields: its columns, its buttons and its state. */
export interface SplitViewParts {
  /** The first column: a `<section>` named `Sidebar`. */
  Sidebar: WithBoundArgs<typeof Leading, 'view' | 'column'>
  /** The optional middle column, for a list: a `<section>` named `Content`. */
  Content: WithBoundArgs<typeof Leading, 'view' | 'column'>
  /** The last column, for the main content: a `<section>` named `Detail`. */
  Detail: WithBoundArgs<typeof Detail, 'view'>
  /** A button that hides and shows the sidebar. */
  SidebarToggle: WithBoundArgs<typeof SidebarToggle, 'view'>
  /** A button that goes to the column before, in a compact view. */
  BackButton: WithBoundArgs<typeof BackButton, 'view'>
  /** Which columns a wide view shows. */
  visibility: SplitViewVisibility
  /** Sets which columns a wide view shows. */
  setVisibility: (visibility: SplitViewVisibility) => void
  /**
   * Hides or shows the sidebar. In a compact view, it shows the sidebar column, or with
   * `@compactMode="overlay"` it shows or hides the sidebar over the column that shows.
   */
  toggleSidebar: () => void
  /** The layout from the two breakpoints: `compact`, `medium` or `expanded`. */
  layout: SplitViewLayout
  /** Whether the view is narrower than `@compactBreakpoint`, and shows one column at a time. */
  isCompact: boolean
  /** The column a compact view shows. */
  compactColumn: SplitViewColumn
  /** Sets the column a compact view shows. Call it when the user picks an item. */
  showColumn: (column: SplitViewColumn) => void
  /** Goes to the column before the one a compact view shows. */
  back: () => void
  /**
   * The rail at the right, with `@toolbar` (see it): its block goes at the top of the rail,
   * over the page's `<ShellToolbarItems>`. It renders nothing when the app has no rail.
   */
  Toolbar: WithBoundArgs<typeof ShellToolbarRegion, 'host'>
  /** Whether the app has a rail (this one's or a shell's around it), for a control in `Toolbar`. */
  hasToolbar: boolean
}

export interface SplitViewSignature {
  Args: {
    /** Which columns a wide view shows, controlled: `all`, `double-column` or `detail-only`. */
    visibility?: SplitViewVisibility
    /** The first visibility, uncontrolled. Default `all`. */
    defaultVisibility?: SplitViewVisibility
    /** Called with each new visibility. */
    onVisibilityChange?: (visibility: SplitViewVisibility) => void
    /**
     * How the sidebar shows in a view that is too narrow for its columns side by side: `tile`
     * (the default), `overlay` (over the detail) or `displace` (it pushes the detail).
     */
    mode?: SplitViewMode
    /** Whether the separators move. Default `true`. `false` gives fixed widths and a 1px line. */
    resizable?: boolean
    /** The width in pixels below which the view shows one column at a time. Default 768. */
    compactBreakpoint?: number
    /**
     * The width in pixels from which the view has its expanded layout. From
     * `@compactBreakpoint` to this width, the layout is `medium`: the view is too narrow for
     * its columns side by side, so the sidebar shows as `@mode` says. Default
     * `@compactBreakpoint`, so a view has no medium layout.
     */
    expandedBreakpoint?: number
    /** Called with the layout after the first measure, and then with each new layout. */
    onLayoutChange?: (layout: SplitViewLayout) => void
    /**
     * How a compact view shows its sidebar: `stack` (the default: the sidebar is the first
     * column of the stack) or `overlay` (the toggle shows the sidebar over the column that
     * shows).
     */
    compactMode?: SplitViewCompactMode
    /** The column a compact view shows, controlled. */
    compactColumn?: SplitViewColumn
    /**
     * The first compact column, uncontrolled. Default `sidebar`, or `detail` with
     * `@compactMode="overlay"`.
     */
    defaultCompactColumn?: SplitViewColumn
    /** Called with each new compact column. */
    onCompactColumnChange?: (column: SplitViewColumn) => void
    /**
     * The cookie for the visibility and the column widths. Default `split_view_state`; `false`
     * keeps no cookie. Read it with `splitViewStateFromCookie()`.
     */
    cookieName?: string | false
    /** Its name, for `SplitViewHarness` (`data-test-jn-name`). */
    name?: string
    /**
     * When it renders the rail at the right: `auto` on a screen with a system rail (the iPhone
     * Duo outer screen, in portrait), `on` always, `off` (default) never. Its container sizes
     * it, so only the app knows if it is the app's frame: set `auto` when it is.
     */
    toolbar?: ShellToolbarMode
  }
  Blocks: { default: [SplitViewParts] }
  Element: HTMLDivElement
}

/**
 * Two or three columns side by side: a sidebar, an optional content list and a detail. Joinery's
 * own (shadcn/ui has no split view), after SwiftUI's `NavigationSplitView`. It is built on the
 * `Resizable` primitive, so each line between two columns is a `role="separator"`.
 *
 *   <SplitView as |view|>
 *     <view.Sidebar>…</view.Sidebar>
 *     <view.Content>…</view.Content>
 *     <view.Detail><view.SidebarToggle /> …</view.Detail>
 *   </SplitView>
 *
 * A view narrower than `@compactBreakpoint` shows one column at a time. With
 * `@expandedBreakpoint`, a view between the two breakpoints has a medium layout. It wraps the
 * app, so it is a wrapper for the harnesses (`data-test-jn-wrapper`), and its elements are
 * styled by `data-jn-split-view-*` attributes.
 */
export default class SplitView extends Component<SplitViewSignature> {
  toolbar = new ShellToolbarHost(this, () => this.args.toolbar ?? 'off')

  visibilityState = controllable(this, 'visibility', 'all')
  columnState = controllable(
    this,
    'compactColumn',
    this.args.compactMode === 'overlay' ? 'detail' : 'sidebar',
  )

  /** The view's own width in CSS pixels. Infinity before the first measure. */
  @tracked width = Infinity

  /** Whether a compact view with `@compactMode="overlay"` shows its sidebar over the column. */
  @tracked compactSidebarOpen = false

  /** The last layout that the view gave `@onLayoutChange`: none before its first measure. */
  #layout: SplitViewLayout | undefined

  /**
   * @internal The resizable group that the tiled columns are panels of. A group scales its
   * panels when one comes or goes. Thus each set of columns has a new group, which starts from
   * the widths of the leading columns and gives the detail the rest.
   */
  @cached
  get group(): ResizableGroup {
    void this.visibility
    void this.layout
    void this.sidebarLayout
    return new ResizableGroup({
      disabled: () => this.args.resizable === false,
      disableCursor: () => this.args.resizable === false,
      onLayoutChanged: () => this.layoutChanged,
    })
  }

  #root: HTMLElement | undefined

  /** The width each column needs, which the columns tell when they render. 0 is no column. */
  #needs: Record<SplitViewColumn, number> = { sidebar: 0, content: 0, detail: 0 }

  /** The widths the user gave the leading columns, for the cookie and for a column that returns. */
  @tracked widths: { sidebar?: number; content?: number } = {}

  /** The element that had focus when an overlaid sidebar opened, for focus to go back to. */
  #opener: HTMLElement | undefined

  /** Whether the overlaid sidebar takes focus when it renders: only when the user opened it. */
  #focusSidebar = false

  /** Whether focus was in the view when a compact view changed its column. */
  #moveFocus = false

  get visibility(): SplitViewVisibility {
    return this.visibilityState.value
  }

  get compactMode(): SplitViewCompactMode {
    return this.args.compactMode ?? 'stack'
  }

  /** Whether a compact view keeps its sidebar out of the stack, and shows it over a column. */
  get overlaysCompact(): boolean {
    return this.compactMode === 'overlay'
  }

  /**
   * The column a compact view shows. With `@compactMode="overlay"` the sidebar is not a column
   * of the stack, so a compact column of `sidebar` shows the detail.
   */
  get compactColumn(): SplitViewColumn {
    const column = this.columnState.value
    return this.overlaysCompact && column === 'sidebar' ? 'detail' : column
  }

  /** The layout from the view's width and its two breakpoints. */
  get layout(): SplitViewLayout {
    return layoutFor(this.width, this.args.compactBreakpoint, this.args.expandedBreakpoint)
  }

  get isCompact(): boolean {
    return this.layout === 'compact'
  }

  /** Whether the sidebar shows: in a wide view by its visibility, in a compact overlay when open. */
  get isSidebarShown(): boolean {
    if (this.isCompact && this.overlaysCompact) return this.compactSidebarOpen
    return this.visibility === 'all'
  }

  /** @internal Whether the view renders its sidebar toggles. */
  get hasSidebarToggle(): boolean {
    return !this.isCompact || this.overlaysCompact
  }

  /** The first column of the compact stack: the sidebar, or with an overlay the next one. */
  get #firstColumn(): SplitViewColumn {
    if (!this.overlaysCompact) return 'sidebar'
    return this.#needs.content ? 'content' : 'detail'
  }

  get canGoBack(): boolean {
    return this.isCompact && this.compactColumn !== this.#firstColumn
  }

  /**
   * How the view shows its sidebar. A wide view has it `overlaid` or `displaced` only in the
   * medium layout, or while it is narrower than the widths its columns need. The needs are not
   * tracked: they are known after the first render, and the width is not known before that. A
   * compact view has it only with `@compactMode="overlay"`: `overlaid` or `hidden`.
   */
  get sidebarLayout(): 'tiled' | 'overlaid' | 'displaced' | 'hidden' | undefined {
    if (this.isCompact && !this.overlaysCompact) return undefined
    if (!this.isSidebarShown) return 'hidden'
    return this.isCompact ? 'overlaid' : this.#wideSidebar
  }

  /** How a wide view shows its sidebar while it shows. */
  get #wideSidebar(): 'tiled' | 'overlaid' | 'displaced' {
    const mode = this.args.mode ?? 'tile'
    if (mode === 'tile' || this.#fits) return 'tiled'
    return mode === 'overlay' ? 'overlaid' : 'displaced'
  }

  /** Whether a wide view has room for its columns side by side. */
  get #fits(): boolean {
    const { sidebar, content, detail } = this.#needs
    return this.layout === 'expanded' && this.width >= sidebar + content + detail
  }

  /** @internal A column tells the width it needs. */
  note = (column: SplitViewColumn, width: number): undefined => {
    this.#needs[column] = width
  }

  /**
   * @internal Whether a leading column renders. A compact view renders each, and shows one;
   * with `@compactMode="overlay"` it renders the sidebar only while it is over the column.
   */
  shows = (column: 'sidebar' | 'content'): boolean => {
    if (column === 'sidebar')
      return this.isCompact && !this.overlaysCompact ? true : this.isSidebarShown
    return this.isCompact || this.visibility !== 'detail-only'
  }

  /** @internal Whether a leading column is over the detail, not a panel of the group. */
  floats = (column: 'sidebar' | 'content'): boolean =>
    column === 'sidebar' && this.sidebarLayout === 'overlaid'

  /** @internal */
  columnId = (column: SplitViewColumn): string => idFor(this, column)

  /** @internal A column's first width: the one the user gave it, or its default. */
  widthOf = (column: 'sidebar' | 'content', fallback: number): number =>
    this.widths[column] ?? fallback

  setVisibility = (visibility: SplitViewVisibility): void => {
    const hides = this.isSidebarShown && visibility !== 'all'
    const active = this.#root?.ownerDocument.activeElement
    if (hides) this.#keepFocus(active)
    this.visibilityState.set(visibility)
    if (!hides && this.sidebarLayout === 'overlaid' && !this.#focusSidebar) {
      this.#opener = active instanceof HTMLElement ? active : undefined
      this.#focusSidebar = true
    }
    this.#save()
  }

  /**
   * The sidebar goes from the page when it hides, so focus in it would be lost. Focus goes to
   * the element that opened an overlaid sidebar, or to a toggle outside the sidebar.
   */
  #keepFocus(active: Element | null | undefined): void {
    const sidebar = this.#column('sidebar')
    const opener = this.#opener
    this.#opener = undefined
    if (!sidebar || !active || !(sidebar === active || sidebar.contains(active))) return
    const target = opener?.isConnected
      ? opener
      : [...this.#root!.querySelectorAll<HTMLElement>('[data-jn-split-view-toggle]')].find(
          toggle => !sidebar.contains(toggle),
        )
    target?.focus()
  }

  /** Shows or hides the sidebar over the column of a compact view with an overlay. */
  #setCompactSidebar(open: boolean): void {
    if (open === this.compactSidebarOpen) return
    const active = this.#root?.ownerDocument.activeElement
    if (open) {
      this.#opener = active instanceof HTMLElement ? active : undefined
      this.#focusSidebar = true
    } else {
      this.#keepFocus(active)
    }
    this.compactSidebarOpen = open
  }

  toggleSidebar = (): void => {
    if (this.isCompact && this.overlaysCompact) this.#setCompactSidebar(!this.compactSidebarOpen)
    else if (this.isCompact) this.showColumn('sidebar')
    else if (!this.isSidebarShown) this.setVisibility('all')
    else this.setVisibility(this.#needs.content ? 'double-column' : 'detail-only')
  }

  showColumn = (column: SplitViewColumn): void => {
    if (this.isCompact && this.overlaysCompact) {
      // The sidebar is not a column of the stack: it shows over the column. An item picked in
      // it shows its column, and closes it.
      if (column === 'sidebar') return this.#setCompactSidebar(true)
      this.#setCompactSidebar(false)
    }
    const root = this.#root
    this.#moveFocus =
      this.isCompact &&
      column !== this.compactColumn &&
      !!root?.contains(root.ownerDocument.activeElement)
    this.columnState.set(column)
  }

  /**
   * A compact view hides the column that had focus, and a back button can go. Focus then goes
   * to the column that shows, so it is not lost to the body.
   */
  #focusColumn(column: SplitViewColumn): void {
    if (!this.#moveFocus) return
    this.#moveFocus = false
    const active = this.#root?.ownerDocument.activeElement
    // Focus is still on an element that shows: the user keeps it.
    if (active && active !== active.ownerDocument.body && active.getClientRects().length) return
    const target = this.#column(column)
    if (!target) return
    if (!target.hasAttribute('tabindex')) target.setAttribute('tabindex', '-1')
    target.focus({ preventScroll: true })
  }

  back = (): void => {
    const column = this.compactColumn
    // A compact view with an overlay has no sidebar column to go back to.
    const stacked = !(this.isCompact && this.overlaysCompact)
    if (column === 'detail' && this.#needs.content) this.showColumn('content')
    else if (column !== 'sidebar' && stacked) this.showColumn('sidebar')
  }

  #column(column: SplitViewColumn): HTMLElement | null {
    return (
      this.#root?.querySelector<HTMLElement>(
        `:scope > [data-jn-split-view-group] > [data-jn-split-view-column="${column}"]`,
      ) ?? null
    )
  }

  /** The user moved a separator: keeps the widths of the leading columns. */
  layoutChanged = (_: number[], __: ResizableLayoutMap, meta: ResizableLayoutMeta): void => {
    if (!meta.isUserInteraction || this.isCompact) return
    const widths = { ...this.widths }
    for (const column of ['sidebar', 'content'] as const) {
      const width = this.#column(column)?.offsetWidth
      if (width && !this.floats(column)) widths[column] = width
    }
    this.widths = widths
    this.#save()
  }

  #save(): void {
    const name = this.args.cookieName ?? SPLIT_VIEW_COOKIE_NAME
    const doc = this.#root?.ownerDocument
    if (name === false || !doc) return
    const state: SplitViewState = { visibility: this.visibility, ...this.widths }
    const value = encodeURIComponent(JSON.stringify(state))
    doc.cookie = `${name}=${value}; path=/; max-age=${SPLIT_VIEW_COOKIE_MAX_AGE}`
  }

  /** @internal Measures the root (not the window), and hears Escape and the harness. */
  setup: PartModifier = part(() => {
    // The part runs again after each render that changes the column, when the column shows.
    this.#focusColumn(this.compactColumn)
    return this.#setup
  })

  #setup: PartSpec = {
    element: element => {
      this.#root = element
      const measure = () => {
        if (this.isDestroying) return
        // The width the group is wider by while the sidebar displaces the detail.
        element.style.setProperty('--jn-split-view-sidebar', `${this.#needs.sidebar}px`)
        if (element.offsetWidth !== this.width) this.width = element.offsetWidth
        const layout = this.layout
        if (layout === this.#layout) return
        this.#layout = layout
        // The sidebar over a compact column does not stay open in another layout.
        if (layout !== 'compact') this.compactSidebarOpen = false
        this.args.onLayoutChange?.(layout)
      }
      // Not during this render, which has read the width already.
      queueMicrotask(measure)
      const observer = new ResizeObserver(measure)
      observer.observe(element)
      const show = (event: Event) => this.showColumn((event as CustomEvent<SplitViewColumn>).detail)
      // For `SplitViewHarness.showColumn()`, which has no control of the app's to click.
      element.addEventListener('joinery:show-column', show)
      return () => {
        observer.disconnect()
        element.removeEventListener('joinery:show-column', show)
      }
    },
    on: {
      keydown: event => {
        if (event.key !== 'Escape' || this.sidebarLayout !== 'overlaid') return
        event.preventDefault()
        this.toggleSidebar()
      },
    },
  }

  /** @internal The overlaid sidebar takes focus when the user opened it. */
  floating: PartModifier = part(() => ({
    element: element => {
      if (this.#focusSidebar) element.focus({ preventScroll: true })
      this.#focusSidebar = false
    },
  }))

  <template>
    <div
      data-jn-split-view
      data-visibility={{this.visibility}}
      data-mode={{if @mode @mode "tile"}}
      data-sidebar={{this.sidebarLayout}}
      data-layout={{this.layout}}
      data-compact={{if this.isCompact ""}}
      data-compact-mode={{this.compactMode}}
      data-compact-column={{this.compactColumn}}
      data-test-jn="split-view"
      data-test-jn-wrapper
      data-test-jn-name={{@name}}
      ...attributes
      {{this.setup}}
    >
      {{this.toolbar.marker}}
      <div data-jn-split-view-group {{this.group.group disabled=(isFalse @resizable)}}>
        <Provide @data={{this.toolbar}} @key={{ShellToolbarHost}} @element={{false}}>
          {{yield
            (hash
              Sidebar=(component Leading view=this column="sidebar")
              Content=(component Leading view=this column="content")
              Detail=(component Detail view=this)
              SidebarToggle=(component SidebarToggle view=this)
              BackButton=(component BackButton view=this)
              visibility=this.visibility
              setVisibility=this.setVisibility
              toggleSidebar=this.toggleSidebar
              layout=this.layout
              isCompact=this.isCompact
              compactColumn=this.compactColumn
              showColumn=this.showColumn
              back=this.back
              Toolbar=(component ShellToolbarRegion host=this.toolbar)
              hasToolbar=this.toolbar.hasToolbar
            )
          }}
        </Provide>
      </div>
      {{#if this.toolbar.renders}}<ShellToolbarRail @host={{this.toolbar}} />{{/if}}
      {{#if (isOverlaid this.sidebarLayout)}}
        {{! A click away closes the sidebar. The keyboard has Escape and the toggle. }}
        {{! eslint-disable-next-line ember/template-no-invalid-interactive -- The keyboard has Escape and the toggle. }}
        <div data-jn-split-view-backdrop aria-hidden="true" {{on "click" this.toggleSidebar}}></div>
      {{/if}}
    </div>
  </template>
}
