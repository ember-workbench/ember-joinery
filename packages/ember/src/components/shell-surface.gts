import Component from '@glimmer/component'
import type { TOC } from '@ember/component/template-only'
import { isUndefined } from '@sindresorhus/is'
import { dismissable, type PointerDownOutsideEvent } from '@ember-joinery/primitives/dismiss'
import { provided } from '@ember-joinery/primitives/dom-context'
import { Presence } from '@ember-joinery/primitives/presence'
import {
  ShellHost,
  shellSurfaceFocus,
  shellSurfaceSync,
  type ShellOpenSurface,
  type ShellRailBackdrop,
  type ShellSurface as ShellSurfaceKind,
} from '@ember-joinery/primitives/shell'

/** What a surface yields to its blocks. */
export interface ShellSurfaceApi {
  /**
   * Closes the surface, through the shell's machine. The promise resolves when the exit motion
   * of the surface and of its rail set is done. When a route owns the surface, close first and
   * then change the route: `await modal.close()`, then `router.transitionTo(…)`. A route change
   * removes the surface and its controls in one frame, with no motion.
   */
  close: () => Promise<void>
  /**
   * Whether the rail shows a set for this surface: a modal with the rail in the strip, and the
   * menu while it is a surface of the shell. With `false`, give the surface a button of its own
   * that closes it.
   */
  hasRailSet: boolean
}

interface SurfaceArgs {
  /** Whether it is open. The shell's machine opens and closes it with this. */
  open?: boolean
  /** Called with `false` when the machine closes it: Escape, a press outside, `close`. */
  onOpenChange?: (open: boolean) => void
  /** Its name for assistive technology. */
  label: string
  /** What the rail draws under its buttons while this surface is on top. Default: the shell's. */
  railBackdrop?: ShellRailBackdrop
  /**
   * What the mirror shows while this surface is on top, in place of a copy of its content: an
   * element, or a selector in the shell. The edge of a `<video>` is drawn in a `<canvas>` on
   * each frame. A `CameraCapture` in the shell is the source by itself.
   */
  railBackdropSource?: Element | string
  /**
   * Whether it stays rendered while it is closed, hidden and inert, so it opens with no render:
   * its motion starts in the frame of the tap. Default `false`. Give `true` where the content is
   * cheap (the navigation of a menu), and not where it must not exist while closed (a camera
   * that starts when it renders).
   */
  forceMount?: boolean
  /** Its name, for `ShellSurfaceHarness` (`data-test-jn-name`). */
  name?: string
}

export interface ShellSurfaceSignature {
  Args: SurfaceArgs & {
    /** @internal Which surface it is. */
    kind: ShellSurfaceKind
    /** @internal Whether the caller gave a `rail` block: a wrapper always passes one on. */
    hasRail?: boolean
  }
  Blocks: {
    /** Its content. It stays in the width of the page. */
    default: [ShellSurfaceApi]
    /**
     * The rail set of a modal or of the menu: `RailButton`, `RailGroup`, `RailAction`. With no
     * rail, it renders in a row at the top of the surface.
     */
    rail: [ShellSurfaceApi]
  }
  Element: HTMLDivElement
}

/**
 * A surface of the app shell: what a command opens over the page. `ShellSheet`, `ShellTakeOver`,
 * `ShellModal` and `ShellMenu` are this component, one for each kind. It renders in the shell's
 * content stack, under the rail, so it can be full bleed: its background goes under the system
 * strip, and its content stays in the width of the page.
 *
 * The shell's `ShellMachine` owns what is open. `@open` asks the machine to open it. Escape, a
 * press outside (a sheet or a menu) and the yielded `close` go through `machine.close()`, which
 * calls `@onOpenChange` with `false`. Focus moves in when it opens and goes back when it
 * closes. What is under it is inert.
 *
 * It has its final box from the start, and grows from the circle of the control that opened it
 * with `clip-path`: no layout runs while it moves. With `@forceMount` it stays rendered while
 * closed, so the tap that opens it only changes attributes.
 */
class ShellSurface extends Component<ShellSurfaceSignature> implements ShellOpenSurface {
  readonly marker = isUndefined(globalThis.document) ? undefined : document.createTextNode('')

  /** The host of the app shell around it. */
  get host(): ShellHost | undefined {
    return this.marker && provided(this.marker, ShellHost)?.shell
  }

  /** The host and its content stack, or `undefined` with no shell (or no DOM). */
  get stack(): { host: ShellHost; surfaces: HTMLElement } | undefined {
    const host = this.host
    return host?.surfaces ? { host, surfaces: host.surfaces } : undefined
  }

  get kind(): ShellSurfaceKind {
    return this.args.kind
  }

  get railBackdrop(): ShellRailBackdrop | undefined {
    return this.args.railBackdrop
  }

  get railBackdropSource(): Element | string | undefined {
    return this.args.railBackdropSource
  }

  get isOpen(): boolean {
    return this.args.open ?? false
  }

  get forceMount(): boolean {
    return this.args.forceMount ?? false
  }

  /** The menu is full bleed only as a surface of the strip's rail. Else it is a column. */
  get isFull(): boolean {
    return this.kind !== 'menu' || (this.host?.menuIsSurface ?? false)
  }

  /** A take-over has no rail, so focus stays in it. The others share focus with their rail set. */
  get isTrapped(): boolean {
    return this.kind === 'takeOver'
  }

  /** Whether another surface is over it. Not so while it opens: focus must get into it. */
  get isUnder(): boolean {
    return this.host?.isUnder(this) ?? false
  }

  /** Where its rail set goes: the rail, or `null` for a row in the surface. */
  get railTarget(): HTMLElement | null {
    const { kind, host } = this
    if (!host || (kind !== 'menu' && kind !== 'modal')) return null
    return kind === 'menu' && !host.menuIsSurface ? null : host.setTarget(kind)
  }

  /** Whether its rail set floats in the surface: the controls of the page float under it. */
  get floats(): boolean {
    return this.host?.chrome === 'floating'
  }

  get hasRailSet(): boolean {
    const { kind, host } = this
    if (kind === 'menu') return host?.menuIsSurface ?? false
    return kind === 'modal' && host?.chrome === 'rail'
  }

  get api(): ShellSurfaceApi {
    return { close: this.close, hasRailSet: this.hasRailSet }
  }

  closed(): void {
    if (this.isOpen) this.args.onOpenChange?.(false)
  }

  close = (): Promise<void> => {
    const host = this.host
    host?.close(this)
    return host?.atRest() ?? Promise.resolve()
  }

  /** Escape, or a press outside: only the surface on top, and not under a context menu. */
  dismiss = (): void => {
    const host = this.host
    if (host?.isTop(this) && host.machine?.contextGroup === undefined) host.close(this)
  }

  /** A press on the rail is not outside. A modal and a take-over have no outside. */
  pressOutside = (event: PointerDownOutsideEvent): void => {
    const { clientX: x, clientY: y } = event.detail.originalEvent
    const rail = this.host?.rail?.getBoundingClientRect()
    const onRail = rail && x >= rail.left && x <= rail.right && y >= rail.top && y <= rail.bottom
    if (onRail || this.kind === 'modal' || this.kind === 'takeOver') event.preventDefault()
  }

  /** Focus that moves to the rail does not close it. */
  keep = (event: Event): void => event.preventDefault()

  <template>
    {{this.marker}}
    {{#let this.stack as |stack|}}{{#if stack}}
        <Presence @present={{this.isOpen}} @forceMount={{this.forceMount}} as |presence|>
          {{#in-element stack.surfaces insertBefore=null}}
            {{#let (either presence.isPresent presence.isExiting) as |shows|}}
              {{!
                A surface that stays rendered is at rest while it does not show (`data-idle`):
                hidden, inert, and no surface for a harness.
              }}
              <div
                role="dialog"
                aria-modal={{if this.isTrapped "true"}}
                aria-label={{@label}}
                tabindex="-1"
                data-jn-shell-surface
                data-kind={{@kind}}
                data-full={{if this.isFull ""}}
                data-state={{if this.isOpen "open" "closed"}}
                data-idle={{unless shows ""}}
                data-chrome={{this.host.chrome}}
                data-rail-backdrop={{@railBackdrop}}
                inert={{either this.isUnder (not shows)}}
                data-test-jn={{if shows "shell-surface"}}
                data-test-jn-name={{@name}}
                ...attributes
                {{presence.ref}}
                {{shellSurfaceSync stack.host this this.isOpen}}
                {{shellSurfaceFocus shows this.isTrapped}}
                {{dismissable
                  enabled=shows
                  onDismiss=this.dismiss
                  onPointerDownOutside=this.pressOutside
                  onFocusOutside=this.keep
                }}
              >
                <div data-jn-shell-surface-inner>
                  {{#if @hasRail}}
                    <SurfaceRail @surface={{this}} @kind={{@kind}}>{{yield
                        this.api
                        to="rail"
                      }}</SurfaceRail>
                  {{/if}}
                  {{yield this.api}}
                </div>
              </div>
            {{/let}}
          {{/in-element}}
        </Presence>
      {{/if}}{{/let}}
  </template>
}

/** The rail set of a surface: in the rail, or a row in the surface where it has no rail. */
const SurfaceRail: TOC<{
  Args: { surface: Pick<ShellSurface, 'railTarget' | 'floats'>; kind: ShellSurface['kind'] }
  Blocks: { default: [] }
}> = <template>
  {{#if @surface.railTarget}}
    {{#in-element @surface.railTarget insertBefore=null}}
      {{yield}}
    {{/in-element}}
  {{else if @surface.floats}}
    {{! No strip: the set floats in the surface, as the page's set floats on the page. }}
    <div data-jn-shell-surface-bar data-jn-shell-toolbar data-chrome="floating">
      <div data-jn-rail-set={{@kind}} data-on>{{yield}}</div>
    </div>
  {{else}}
    <div data-jn-shell-surface-bar>{{yield}}</div>
  {{/if}}
</template>

/** The signature of `ShellSheet`, `ShellTakeOver`, `ShellModal` and `ShellMenu`. */
export interface ShellSurfaceKindSignature {
  Args: SurfaceArgs
  Blocks: ShellSurfaceSignature['Blocks']
  Element: HTMLDivElement
}

type Surface = TOC<ShellSurfaceKindSignature>

function either(a: unknown, b: unknown): boolean {
  return Boolean(a) || Boolean(b)
}

function not(value: unknown): boolean {
  return !value
}

/**
 * A modal beside the rail: it covers the page only, from a gap at the top. The rail stays and
 * still works. A press outside it closes it.
 *
 *   <ShellSheet @label="New post" @open={{this.newPost}} @onOpenChange={{this.setNewPost}}>…</ShellSheet>
 */
export const ShellSheet: Surface = <template>
  <ShellSurface
    @kind="sheet"
    @open={{@open}}
    @onOpenChange={{@onOpenChange}}
    @label={{@label}}
    @railBackdrop={{@railBackdrop}}
    @railBackdropSource={{@railBackdropSource}}
    @forceMount={{@forceMount}}
    @name={{@name}}
    ...attributes
    as |surface|
  >{{yield surface}}</ShellSurface>
</template>

/**
 * The whole screen, with no rail. Its content stays in the width of the page, so no line runs
 * under the clock, and its background is free to draw in the strip. Give it a button of its own
 * that closes it (the block's `close`).
 */
export const ShellTakeOver: Surface = <template>
  <ShellSurface
    @kind="takeOver"
    @open={{@open}}
    @onOpenChange={{@onOpenChange}}
    @label={{@label}}
    @railBackdrop={{@railBackdrop}}
    @railBackdropSource={{@railBackdropSource}}
    @forceMount={{@forceMount}}
    @name={{@name}}
    ...attributes
    as |surface|
  >{{yield surface}}</ShellSurface>
</template>

/**
 * The whole screen, with a rail set of its own: put a back button, its commands and its main
 * action in its `rail` block.
 *
 *   <ShellModal @label="Camera" @open={{this.camera}} @onOpenChange={{this.setCamera}}>
 *     <:rail as |modal|>
 *       <RailButton @icon={{ArrowLeft}} @label="Back" {{on "click" modal.close}} />
 *       <RailAction @icon={{Circle}} @label="Shutter" {{on "click" this.shoot}} />
 *     </:rail>
 *     <:default>…</:default>
 *   </ShellModal>
 */
export const ShellModal: Surface = <template>
  <ShellSurface
    @kind="modal"
    @hasRail={{has-block "rail"}}
    @open={{@open}}
    @onOpenChange={{@onOpenChange}}
    @label={{@label}}
    @railBackdrop={{@railBackdrop}}
    @railBackdropSource={{@railBackdropSource}}
    @forceMount={{@forceMount}}
    @name={{@name}}
    ...attributes
  >
    <:rail as |surface|>{{yield surface to="rail"}}</:rail>
    <:default as |surface|>{{yield surface}}</:default>
  </ShellSurface>
</template>

/**
 * The menu of the app. With the rail in the strip and the phone closed, it is a full-bleed card
 * that slides in from the left, and the rail shows its set: its `rail` block (put the menu
 * button there, in the same place as in the page's set, so it stays where it is), and then the
 * controls of each `<ShellMenuItems>` in the shell. Else it is a column at the left of the page,
 * with no rail set (`hasRailSet` is `false`): give it a button of its own that closes it.
 * `Sidebar` renders this for you in the closed postures, with its trigger in the `rail` block.
 *
 *   <shell.Menu @label="Menu" @open={{this.menu}} @onOpenChange={{this.setMenu}} as |menu|>
 *     <ShellMenuItems>
 *       <RailButton @icon={{Menu}} @label="Menu" {{on "click" menu.close}} />
 *       <RailButton @icon={{Settings}} @label="Settings" {{on "click" this.settings}} />
 *       <RailAction @icon={{Camera}} @label="Camera" {{on "click" this.camera}} />
 *     </ShellMenuItems>
 *     {{#unless menu.hasRailSet}}<Button {{on "click" menu.close}}>Close</Button>{{/unless}}
 *     …
 *   </shell.Menu>
 */
export const ShellMenu: Surface = <template>
  <ShellSurface
    @kind="menu"
    @hasRail={{has-block "rail"}}
    @open={{@open}}
    @onOpenChange={{@onOpenChange}}
    @label={{@label}}
    @railBackdrop={{@railBackdrop}}
    @railBackdropSource={{@railBackdropSource}}
    @forceMount={{@forceMount}}
    @name={{@name}}
    ...attributes
  >
    <:rail as |surface|>{{yield surface to="rail"}}</:rail>
    <:default as |surface|>{{yield surface}}</:default>
  </ShellSurface>
</template>
