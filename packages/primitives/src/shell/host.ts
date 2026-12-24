// The DOM side of the app shell: what a shell root owns (the posture, the machine, the parts of
// the rail) and the modifiers that do the work the machine asks for.
import Modifier from 'ember-modifier'
import { isString } from '@sindresorhus/is'
import { tracked } from '@glimmer/tracking'
import { isDestroyed, isDestroying, registerDestructor } from '@ember/destroyable'
import { buildWaiter } from '@ember/test-waiters'
import { provideAt, provided } from '../dom-context.gts'
import { createFocusScope, type FocusScopeHandle } from '../focus-scope.gts'
import {
  RAIL_CENTRE_LINE,
  devicePosture,
  type DevicePosture,
  type TrackedDevicePosture,
} from '../device-posture.ts'
import {
  ShellSplashState,
  shellMachine,
  type ShellCaptureKind,
  type ShellMachine,
  type ShellRailSet,
  type ShellSurface,
} from './machine.ts'

/** When a shell root renders its toolbar: `auto` where the device asks for one, `on` always, `off` never. */
export type ShellToolbarMode = 'auto' | 'on' | 'off'

/**
 * Where the controls of the app are: `rail` (in the system strip), `floating` (on the content),
 * `docked` (a column at the right of the root, from `@toolbar="on"` with no strip) or `bar` (in
 * place, as standard controls).
 */
export type ShellChrome = 'rail' | 'floating' | 'docked' | 'bar'

/**
 * How much the shell moves: `full`, `reduced` (plain fades, no springs and no scale) or `none`
 * (a rail set changes in one frame, and each surface has the plain fade).
 */
export type ShellMotion = 'full' | 'reduced' | 'none'

/** What the rail draws under its buttons. */
export type ShellRailBackdrop = 'none' | 'mirror'

/** An open surface, as the host knows it. */
export interface ShellOpenSurface {
  readonly kind: ShellSurface
  /** Its own choice for the rail backdrop, over that of the shell. */
  readonly railBackdrop?: ShellRailBackdrop
  /** What the mirror shows while it is on top, in place of a copy of its content. */
  readonly railBackdropSource?: Element | string
  /** The machine closed it: the surface tells its owner. */
  closed(): void
}

export interface ShellHostOptions {
  /** The root is an app shell: the outermost one owns the machine and the surfaces. */
  shell?: boolean
  /** The shell's `@railBackdrop`. */
  railBackdrop?: () => ShellRailBackdrop | undefined
  /** The shell's `@motion`: `auto` (or nothing) follows the setting of the user. */
  motion?: () => ShellMotion | 'auto' | undefined
}

const waiter = buildWaiter('@ember-joinery/primitives:shell')

/** Runs `work` after the render that is in progress, which has read the state `work` changes. */
export function afterRender(work: () => void): void {
  const token = waiter.beginAsync()
  queueMicrotask(() => {
    try {
      work()
    } finally {
      waiter.endAsync(token)
    }
  })
}

/** Runs `work` after `time` ms. The tests wait for it (`settled()`). */
export function later(time: number, work: () => void): void {
  const token = waiter.beginAsync()
  setTimeout(() => {
    try {
      work()
    } finally {
      waiter.endAsync(token)
    }
  }, time)
}

/** Whether there is a DOM: a server-side render has no `document`, and so no rail. */
const hasDocument = () => globalThis.document !== undefined

function part(name: string, value = ''): HTMLDivElement | undefined {
  if (!hasDocument()) return undefined
  const element = document.createElement('div')
  element.setAttribute(`data-jn-${name}`, value)
  return element
}

/** Each control of the rail that is an item of its set. */
const RAIL_CONTROLS =
  '[data-jn-rail-button], [data-jn-rail-group], [data-jn-rail-tabs], [data-jn-rail-action], [data-slot="sidebar-trigger"]'
/** What a touch in the strip can activate. */
const RAIL_TARGETS = ':is(button, a[href], [role="tab"]):not(:disabled)'
/** What goes down under a finger and springs back: each control of the shell, and a row of a context menu. */
const PRESSABLE =
  ':is([data-jn-rail-button], [data-jn-rail-action], [data-jn-rail-tab], [data-slot="sidebar-trigger"], [data-jn-rail-menu-item], [data-slot="camera-capture"] button, [data-slot="camera-controls"] button):not(:disabled)'
/**
 * The press motion of each control: how long it takes to go down (`--jn-press-time` in the
 * style sheet, 0.12 s), and how far it dips before it springs back. A fast tap shows it all.
 */
const PRESS_TIME = 120
const PRESS_DIP = 0.84
/** How long the shell keeps the control of the last press as the origin of the next surface. */
const ORIGIN_TIME = 3000
/** How far a finger can move in a press that is still a tap. */
const TAP_SLOP = 10
/** How far past the last corner a surface grows: the room of its shadow. */
const GROW_MARGIN = 48

/** A stack of pages, as the host knows it: `ShellStackState`. */
export interface ShellStackLike {
  /** How many pages are over the first one. */
  readonly depth: number
  /** The title of the page under the top one, or `undefined` at the root. */
  readonly previousTitle: string | undefined
  /** The element of the page on top: the mirror of the rail shows it. */
  readonly top: HTMLElement | undefined
  /** Goes back one page. */
  back(): void
  /** Goes back to the first page. */
  toRoot(): void
}

const inside = (box: DOMRect, x: number, y: number) =>
  box.width > 0 && x >= box.left && x <= box.right && y >= box.top && y <= box.bottom

/**
 * The shell of one root (`AppShell`, `WindowFrame`, `SplitView`, `Inspector`). The root makes
 * one, renders `marker` before the `<Provide>` of it, and renders the rail as its last child.
 * The app has one rail at most: the outermost root that asks for one renders it, and the
 * `Toolbar` blocks and items of each root inside it go to that rail. The outermost app shell
 * owns the `ShellMachine` and the surfaces.
 */
export class ShellHost {
  /** Where the root is, to find a host above it. The root renders it first. */
  readonly marker = hasDocument() ? document.createTextNode('') : undefined
  /** What the app's `Toolbar` block renders into: the top of the rail. */
  readonly lead = part('shell-toolbar-lead')
  /** What `<ShellToolbarItems>` render into: under the app's controls. */
  readonly items = part('shell-toolbar-items')
  /** What the open surfaces render into: the content stack. The shell renders it. */
  readonly surfaces = part('shell-surfaces')
  /** The rail sets of the menu and of a modal. */
  readonly sets = { menu: part('rail-set', 'menu'), modal: part('rail-set', 'modal') }
  /** What the `rail` block of the menu renders into: the top of the menu set (its trigger). */
  readonly menuLead = part('shell-toolbar-lead')
  /** What `<ShellMenuItems>` render into: the menu set, under its trigger. */
  readonly menuItems = part('shell-toolbar-items')
  /** What a context menu renders into: over the content and the rail. The shell renders it. */
  readonly overlay = part('shell-overlay')
  /** What was pressed last: a surface grows from it. */
  origin: Element | undefined
  /**
   * The circle of `origin` in the content stack, in CSS pixels: its centre, its radius, and the
   * radius that covers the stack from there. Measured at the press, before the render that
   * opens the surface, so the open does no layout of its own.
   */
  originCircle:
    { x: number; y: number; from: number; to: number; action: boolean; at: number } | undefined
  /** The stack that shows (`ShellStack`): the rail gives it a Back control while it has depth. */
  @tracked stack: ShellStackLike | undefined
  /** The video of a capture in this shell: the mirror shows it, in place of a copy. */
  @tracked captureSource: Element | undefined

  readonly #parent: object
  readonly #mode: () => ShellToolbarMode | 'never'
  readonly #options: ShellHostOptions
  #reader?: TrackedDevicePosture
  #machine?: ShellMachine
  /** The open surfaces, as `machine.stack` has them. */
  readonly #open: [surface: ShellOpenSurface, element: HTMLElement][] = []

  /**
   * @param parent the root, which the posture reader and the machine live as long as
   * @param mode the root's mode; `never` for a root that is not the app's frame
   */
  constructor(
    parent: object,
    mode: () => ShellToolbarMode | 'never',
    options: ShellHostOptions = {},
  ) {
    this.#parent = parent
    this.#mode = mode
    this.#options = options
    if (this.menuLead && this.menuItems) this.sets.menu?.append(this.menuLead, this.menuItems)
    // The root renders these after its block: what is in them finds this host from the start.
    for (const part of [
      this.lead,
      this.items,
      this.surfaces,
      this.overlay,
      this.sets.menu,
      this.sets.modal,
    ]) {
      if (part) provideAt(part, ShellHost, () => this)
    }
  }

  /** The host of a root around this one, if any. */
  get outer(): ShellHost | undefined {
    return this.marker && provided(this.marker, ShellHost)
  }

  /** The host of the outermost app shell: it owns the machine and the surfaces. */
  get shell(): ShellHost | undefined {
    return this.outer?.shell ?? (this.#options.shell ? this : undefined)
  }

  get #own(): TrackedDevicePosture {
    return (this.#reader ??= devicePosture(this.#parent))
  }

  /** The posture of the device: that of the app shell, or this root's own. */
  get posture(): DevicePosture {
    return (this.shell ?? this).#own.current
  }

  /**
   * The safe offset of the rail in the strip, in CSS pixels: where the first control starts from
   * the top, with the room for the larger island while the app captures, and where the last one
   * ends from the bottom. Each is 0 with no strip. The shell root has the same values as
   * `--jn-rail-top` and `--jn-rail-bottom`.
   */
  get railOffset(): { top: number; bottom: number } {
    const posture = this.posture
    if (posture.chrome !== 'rail') return { top: 0, bottom: 0 }
    return {
      top: this.machine?.railTop ?? posture.railTop,
      bottom: posture.railBottom,
    }
  }

  /** The machine of the app shell, or `undefined` for a root in no app shell. */
  get machine(): ShellMachine | undefined {
    const shell = this.shell
    if (!shell) return undefined
    if (!shell.#machine) {
      const machine = (shell.#machine = shellMachine(shell.#parent))
      // The machine is new: no render has read it.
      machine.measured(shell.#own.current)
      machine.on(machine.surfaceClosed, event => {
        if (event['surface'] === 'contextMenu') return
        shell.#open.pop()?.[0].closed()
        shell.#hideUnder()
      })
    }
    return shell.#machine
  }

  /** What this root asks for, before the roots around it have their say. */
  get #chrome(): ShellChrome {
    const mode = this.#mode()
    if (mode === 'off' || mode === 'never') return 'bar'
    const chrome = this.#own.current.chrome
    // A root that is not an app shell has no stacks: its rail is a column in its own box.
    if (!this.#options.shell) return mode === 'on' || chrome === 'rail' ? 'docked' : 'bar'
    if (mode === 'on') return chrome === 'rail' ? 'rail' : 'docked'
    return chrome
  }

  /** Whether this root asks for a rail. */
  get asks(): boolean {
    return this.#chrome !== 'bar'
  }

  /** The host that renders the app's rail: the outermost one that asks for it, if any. */
  get owner(): ShellHost | undefined {
    return this.outer?.owner ?? (this.asks ? this : undefined)
  }

  /** Whether this root renders the rail. */
  get renders(): boolean {
    return this.owner === this
  }

  /** Whether the app has a rail: this root's, or one of a root around it. */
  get hasToolbar(): boolean {
    return this.owner !== undefined
  }

  /** Where the controls of the app are. */
  get chrome(): ShellChrome {
    const owner = this.owner
    return owner ? owner.#chrome : 'bar'
  }

  /** The chrome that this root lays itself out for: `bar` unless it renders the rail. */
  get layout(): ShellChrome {
    return this.renders ? this.#chrome : 'bar'
  }

  /** The set that the rail shows. A rail with no machine has the main set only. */
  get railSet(): ShellRailSet {
    return (this.shell === this ? this.machine?.railSet : undefined) ?? 'main'
  }

  /** Where items go: the rail's items, or `null` to render in place. */
  get target(): HTMLElement | null {
    return this.owner?.items ?? null
  }

  /** Where a `Toolbar` block goes: the top of the rail, or `null` when there is no rail. */
  get leadTarget(): HTMLElement | null {
    return this.owner?.lead ?? null
  }

  /**
   * Where the rail set of a menu or a modal goes, or `null` to render it in the surface. Floating
   * controls are under the surfaces, so a surface holds its own set there.
   */
  setTarget(set: 'menu' | 'modal'): HTMLElement | null {
    const shell = this.shell
    if (!shell?.renders || shell.#chrome === 'floating') return null
    return (set === 'menu' ? shell.menuLead : shell.sets.modal) ?? null
  }

  /** Where `<ShellModalItems>` go: the rail set of a modal, or `null` with no rail in the strip. */
  get modalTarget(): HTMLElement | null {
    const shell = this.shell
    return (shell?.renders && shell.#chrome === 'rail' && shell.sets.modal) || null
  }

  /** Where `<ShellMenuItems>` go: the menu set, or `null` when the menu is not a surface. */
  get menuTarget(): HTMLElement | null {
    const shell = this.shell
    return (shell?.menuIsSurface && shell.menuItems) || null
  }

  /** The rail's element, while it is rendered. */
  get rail(): HTMLElement | null {
    return this.owner?.lead?.closest<HTMLElement>('[data-jn-shell-toolbar]') ?? null
  }

  /**
   * Whether the app menu is a surface of the shell: in the strip's rail, with the phone closed.
   * It is then full bleed and has its own rail set. Else it is a column (a sidebar).
   */
  get menuIsSurface(): boolean {
    const shell = this.shell
    if (!shell?.renders || shell.#chrome !== 'rail') return false
    const posture = shell.#own.current.posture
    return posture === 'closedPortrait' || posture === 'closedLandscape'
  }

  /**
   * Whether the app's own controls (the `Toolbar` block) float on the page while the rail is in
   * the strip: open in landscape, the menu button stays at the top left of the page.
   */
  get leadFloats(): boolean {
    const shell = this.shell
    return (
      shell?.renders === true &&
      shell.#chrome === 'rail' &&
      shell.#own.current.posture === 'openLandscape'
    )
  }

  /**
   * Whether the page has room for a list and a detail side by side: open in landscape, with
   * the rail in the strip. `ShellSplit` shows its two sides then.
   */
  get isSplit(): boolean {
    return this.leadFloats
  }

  /** What the rail draws under its buttons: the choice of the highest surface that has one, else the shell's. */
  get railBackdrop(): ShellRailBackdrop {
    const shell = this.shell
    // The stack is tracked; the list of surfaces changes with it.
    void shell?.machine?.stack
    if (!shell) return 'none'
    const own = shell.#open.map(([surface]) => surface.railBackdrop).filter(Boolean)
    return own.at(-1) ?? shell.#options.railBackdrop?.() ?? 'none'
  }

  /** What the mirror shows in place of the content: the choice of the surface on top, else a capture. */
  get railBackdropSource(): Element | string | undefined {
    const shell = this.shell
    void shell?.machine?.stack
    return shell ? (shell.#open.at(-1)?.[0].railBackdropSource ?? shell.captureSource) : undefined
  }

  /** The element of the surface on top, or `undefined` on the page. */
  get topElement(): HTMLElement | undefined {
    const shell = this.shell
    void shell?.machine?.stack
    return shell ? shell.#open.at(-1)?.[1] : undefined
  }

  /** How much the shell moves: the app's choice (`@motion`), else the setting of the user. */
  get motion(): ShellMotion {
    const asked = (this.shell ?? this).#options.motion?.()
    if (asked && asked !== 'auto') return asked
    const reduce = globalThis.matchMedia?.('(prefers-reduced-motion: reduce)').matches ?? false
    return reduce ? 'reduced' : 'full'
  }

  /** Whether the shell uses no springs and no scale. Read when the shell renders. */
  get reducedMotion(): boolean {
    return this.motion !== 'full'
  }

  /**
   * The app turned its camera, microphone or screen capture on: the controls leave room for
   * the larger island. Call `captureStopped()` when the capture ends.
   */
  captureStarted = (kind: ShellCaptureKind = 'camera'): void => {
    this.machine?.captureStarted(kind)
  }

  /** The app turned its capture off. */
  captureStopped = (): void => {
    this.machine?.captureStopped()
  }

  /** The app has rendered: the splash goes, also one in the page's own HTML. */
  ready(): void {
    const machine = this.machine
    if (machine?.splash !== ShellSplashState.Showing) return
    machine.ready()
    for (const splash of document.querySelectorAll('[data-jn-shell-splash]:not([data-state])')) {
      splash.setAttribute('data-done', '')
    }
  }

  // ----- Surfaces --------------------------------------------------------------------------

  get #alive(): boolean {
    return !isDestroying(this.#parent) && !isDestroyed(this.#parent)
  }

  /** Whether `surface` is the one on top. */
  isTop(surface: ShellOpenSurface): boolean {
    void this.machine?.stack
    return this.#open.at(-1)?.[0] === surface
  }

  /** Whether another surface is open over `surface`. `false` for a surface that is not open. */
  isUnder(surface: ShellOpenSurface): boolean {
    void this.machine?.stack
    const at = this.#open.findIndex(([open]) => open === surface)
    return at >= 0 && at < this.#open.length - 1
  }

  /** Opens `surface` through the machine. A surface that the machine refuses is told it closed. */
  open(surface: ShellOpenSurface, element: HTMLElement): void {
    const machine = this.machine
    if (!machine || !this.#alive) return
    const levels = machine.stack.length
    if (surface.kind === 'menu') machine.openMenu()
    else if (surface.kind === 'sheet') machine.openSheet()
    else if (surface.kind === 'takeOver') machine.openTakeOver()
    else machine.openModal()
    if (machine.stack.length === levels) return surface.closed()
    this.#open.push([surface, element])
    // A surface that stays rendered keeps its place in the document: the level puts it on top.
    element.style.setProperty('z-index', String(this.#open.length))
    this.#growFrom(element)
    this.#hideUnder()
  }

  /** Closes `surface`, and each level over it, through the machine. */
  close(surface: ShellOpenSurface): void {
    const at = this.#open.findIndex(([open]) => open === surface)
    const machine = this.machine
    if (at < 0 || !machine || !this.#alive) return
    // One close for each level, and one more for a context menu.
    for (let closes = this.#open.length - at + 1; closes > 0 && this.#open.length > at; closes--) {
      machine.close()
    }
  }

  /**
   * Resolves when the motions of the style sheet in the shell are at their end: the exit of a
   * surface, and the change of the rail set. It looks after the render that the change asked
   * for. The spring of a press is not one of them. It resolves after `REST_LIMIT` ms at most.
   *
   *   await shell.atRest()
   *   this.router.transitionTo('posts')
   */
  atRest(): Promise<void> {
    const root = (this.shell ?? this).surfaces?.parentElement
    return new Promise(done => {
      later(0, () => {
        const motions = root ? styleMotions(root) : []
        if (motions.length === 0) return done()
        const token = waiter.beginAsync()
        const limit = new Promise(end => setTimeout(end, REST_LIMIT))
        void Promise.race([Promise.allSettled(motions.map(motion => motion.finished)), limit]).then(
          () => {
            waiter.endAsync(token)
            done()
          },
        )
      })
    })
  }

  /** Measures the circle of what was pressed. The press calls it before the app renders. */
  pressed(origin: Element | undefined): void {
    this.origin = origin
    this.originCircle = undefined
    const from = origin?.getBoundingClientRect()
    const base = this.surfaces?.getBoundingClientRect()
    if (!from?.width || !base?.width || !this.surfaces) return
    // A rectangle of the screen is not in CSS pixels when an ancestor has a scale (a test).
    const scale = base.width / this.surfaces.offsetWidth || 1
    const x = (from.left + from.width / 2 - base.left) / scale
    const y = (from.top + from.height / 2 - base.top) / scale
    const [width, height] = [base.width / scale, base.height / scale]
    // The corner that is the most far away, and room for the shadow of a sheet.
    const to = Math.hypot(Math.max(x, width - x), Math.max(y, height - y)) + GROW_MARGIN
    this.originCircle = {
      x,
      y,
      from: Math.min(from.width, from.height) / scale / 2,
      to,
      // Its colour too: the control can be out of the document when the surface opens.
      action: origin!.matches('[data-jn-rail-action]'),
      at: performance.now(),
    }
  }

  /**
   * The surface grows from the circle of what was pressed, in the accent for the main action.
   * It only writes: the style sheet makes the circle from `--jn-from-*` (`clip-path`).
   */
  #growFrom(element: HTMLElement): void {
    // The app can open the surface a moment after the press (a server call, a route change),
    // when the control is no more in the document: the circle of the press is kept for a time.
    const kept = this.originCircle
    const circle = kept && performance.now() - kept.at < ORIGIN_TIME ? kept : undefined
    const put = (name: string, value: number | undefined) =>
      value === undefined
        ? element.style.removeProperty(name)
        : element.style.setProperty(name, `${value}px`)
    put('--jn-from-x', circle?.x)
    put('--jn-from-y', circle?.y)
    put('--jn-from-r', circle?.from)
    put('--jn-to-r', circle?.to)
    element.toggleAttribute('data-from-action', circle?.action === true)
  }

  /**
   * What is under an open surface is inert. The rail in the strip is not: it shows the set of the
   * top. Controls that float on the page are under the surface, so they are inert too.
   *
   * shortcut: set when a surface opens or closes, not when the posture changes under an open
   * surface; do it in `shellRoot` if that case shows a control that must not work.
   */
  #hideUnder(): void {
    const any = this.#open.length > 0
    const floating = this.#chrome === 'floating'
    for (const child of this.surfaces?.parentElement?.children ?? []) {
      if (child === this.surfaces || !(child instanceof HTMLElement)) continue
      if (child.matches('[data-jn-shell-mirror], [data-jn-shell-overlay]')) continue
      // The rail in the strip shows the set of the top.
      if (floating || !child.matches('[data-jn-shell-toolbar]')) child.inert = any
    }
    if (this.lead) this.lead.inert = any && this.leadFloats
  }

  /** The control of the set that shows whose rectangle holds the point. */
  controlAt(x: number, y: number): HTMLElement | undefined {
    if (this.layout !== 'rail') return undefined
    // A context menu is over the rail: while it is open, only its rows take a touch.
    const controls =
      this.machine?.contextGroup === undefined
        ? this.rail?.querySelectorAll<HTMLElement>(`[data-jn-rail-set][data-on] ${RAIL_TARGETS}`)
        : this.overlay?.querySelectorAll<HTMLElement>(
            '[data-jn-rail-menu][data-state="open"] [role="menuitem"]:not(:disabled)',
          )
    return Array.from(controls ?? []).find(
      control => !control.closest('[inert]') && inside(control.getBoundingClientRect(), x, y),
    )
  }

  /**
   * The control that a pointer event is on. A touch in the strip has `<html>` as its target, so
   * the control is the one whose rectangle holds the point. Each other event has its own target.
   */
  controlFor(event: PointerEvent): { control: HTMLElement; inStrip: boolean } | undefined {
    const { target } = event
    const document = this.marker?.ownerDocument
    if (!(target instanceof Element) || !document) return undefined
    if (target === document.documentElement || target === document.body) {
      const control = this.controlAt(event.clientX, event.clientY)
      return control && { control, inStrip: true }
    }
    const control = target.closest<HTMLElement>(PRESSABLE)
    const root = this.surfaces?.parentElement
    return control && root?.contains(control) ? { control, inStrip: false } : undefined
  }
}

// ----- The root ------------------------------------------------------------------------------

interface ShellRootSignature {
  Element: HTMLElement
  Args: {
    Positional: [host: ShellHost]
    Named: {
      /** The app has rendered. */
      ready: boolean
      /** The root's own `@fullscreen`. */
      fullscreen: boolean
      /** What the mirror shows, in place of the content: an element, or a selector in the root. */
      mirrorSource?: Element | string
    }
  }
}

/**
 * The work of an app shell's root. It gives the root its layout attributes and sizes from the
 * posture, tells the machine of each new measure, keeps the document where it is while the rail
 * is in the strip, and finds the control under a touch in the strip.
 */
export class shellRoot extends Modifier<ShellRootSignature> {
  #listening = false
  #measured: DevicePosture | undefined
  #mirror: (() => void) | undefined
  #mirrorOf: readonly [HTMLElement, Element | string | undefined] | undefined

  override modify(
    root: HTMLElement,
    [host]: [ShellHost],
    { ready, fullscreen, mirrorSource }: ShellRootSignature['Args']['Named'],
  ): void {
    const machine = host.machine
    if (host.shell !== host || !machine) return
    const posture = host.posture
    const rail = host.layout === 'rail'
    // With the rail in the strip the document must not scroll: the content scrolls in its box.
    writeAttributes(root, host, machine, fullscreen || rail)
    writeSizes(root, posture, machine, rail)

    if (posture !== this.#measured) {
      this.#measured = posture
      if (machine.posture !== posture) afterRender(() => machine.measured(posture))
      // The home of the document: the strip, when the strip is on the left.
      if (rail) root.ownerDocument.defaultView?.scrollTo(homeOf(posture), 0)
    }
    if (ready) afterRender(() => host.ready())
    if (!this.#listening) {
      this.#listening = true
      registerDestructor(this, listen(root.ownerDocument, host))
      registerDestructor(this, () => this.#mirror?.())
    }
    this.#syncMirror(root, host, mirrorSource)
  }

  /** Makes the mirror of what is on top, or takes it away. */
  #syncMirror(root: HTMLElement, host: ShellHost, mirrorSource?: Element | string): void {
    const content = contentOnTop(root, host)
    // A selector stays a selector: its element can come into the content later (a camera).
    const source = host.railBackdropSource ?? mirrorSource
    const shows = host.layout === 'rail' && host.railBackdrop === 'mirror'
    const of = shows && content ? ([content, source] as const) : undefined
    // A mirror that takes the place of another comes with a surface or a page that moves: its
    // copy waits until the shell is at rest.
    const atRest = this.#mirror !== undefined
    const was = this.#mirrorOf
    const isSame = of?.[0] === was?.[0] && of?.[1] === was?.[1]
    if (this.#mirror && !isSame) {
      this.#mirror()
      this.#mirror = undefined
    }
    if (of && !this.#mirror) {
      const [box, from] = of
      this.#mirror = isString(from)
        ? mirrorSelector(root, box, from, { atRest })
        : mirrorContent(root, box, from, { atRest })
    }
    this.#mirrorOf = of
  }
}

/**
 * What the mirror shows: the surface on top, else the page of the stack that shows, else the
 * content of the page.
 */
function contentOnTop(root: HTMLElement, host: ShellHost): HTMLElement | null {
  return (
    host.topElement?.querySelector<HTMLElement>('[data-jn-shell-surface-inner]') ??
    host.stack?.top ??
    root.querySelector<HTMLElement>(':scope > [data-jn-app-shell-main]')
  )
}

/** Where the document scrolls to and stays: past a strip on the left. */
const homeOf = ({ strip, stripSide }: DevicePosture): number => (stripSide === 'left' ? strip : 0)

function writeAttributes(
  root: HTMLElement,
  host: ShellHost,
  machine: ShellMachine,
  fullscreen: boolean,
): void {
  const { posture, layout } = host
  const attribute = (name: string, value: string | false) =>
    value === false ? root.removeAttribute(name) : root.setAttribute(name, value)
  attribute('data-chrome', layout)
  attribute('data-posture', posture.posture)
  attribute('data-strip-side', layout === 'rail' ? posture.stripSide : 'none')
  attribute('data-rail-backdrop', host.railBackdrop)
  attribute('data-motion', host.reducedMotion && host.motion)
  // What is open: the surface on top, and a context menu over it.
  attribute('data-surface', machine.stack.at(-1) ?? false)
  attribute('data-overlay', machine.contextGroup !== undefined && 'contextMenu')
  attribute('data-fullscreen', fullscreen && '')
}

/** Writes the sizes through the CSSOM, which a strict Content Security Policy allows. */
function writeSizes(
  root: HTMLElement,
  posture: DevicePosture,
  machine: ShellMachine,
  rail: boolean,
): void {
  const sizes = {
    strip: rail ? `${posture.strip}px` : '0px',
    'page-width': rail ? `${posture.pageWidth}px` : '100%',
    'page-left': rail && posture.stripSide === 'left' ? `${posture.strip}px` : '0px',
    // Installed, 100dvh is not the true height in each posture.
    height: posture.host === 'installed' ? `${posture.height}px` : '100dvh',
    island: `${machine.islandRoom}px`,
  }
  for (const [name, value] of Object.entries(sizes)) {
    root.style.setProperty(`--jn-shell-${name}`, value)
  }
  root.style.setProperty('--jn-rail-top', `${machine.railTop}px`)
  root.style.setProperty('--jn-rail-bottom', `${posture.railBottom}px`)
  root.style.setProperty('--jn-rail-centre-line', `${RAIL_CENTRE_LINE}px`)
}

/**
 * A touch in the strip has <html> as its target, so the browser sends the control no mouse event
 * and no click. The shell sends those of a tap: a tab is chosen on `mousedown`.
 */
function clickAt(control: HTMLElement, event: PointerEvent, view: Window | null): void {
  const { clientX, clientY } = event
  for (const type of ['mousedown', 'mouseup']) {
    control.dispatchEvent(
      new MouseEvent(type, { bubbles: true, cancelable: true, clientX, clientY, view }),
    )
  }
  control.click()
}

/** The listeners of the shell on its document. Returns what removes them. */
function listen(document: Document, host: ShellHost): () => void {
  const view = document.defaultView
  let start: { x: number; y: number; menu: boolean } | undefined
  let held: HTMLElement | undefined
  let bouncy: string | undefined
  let downAt = 0
  // The spring back: the control dips a little more and comes back on the bouncy spring.
  const spring = (control: HTMLElement) => {
    if (host.reducedMotion || !control.isConnected) return
    // Read one time: a read of the style in each tap is a style calculation before the render.
    if (bouncy === undefined) {
      const easing = getComputedStyle(control).getPropertyValue('--jn-spring-bouncy').trim()
      bouncy = CSS.supports('transition-timing-function', easing) ? easing : 'ease-out'
    }
    control.animate([{ transform: `scale(${PRESS_DIP})` }, { transform: 'scale(1)' }], {
      duration: 520,
      easing: bouncy,
    })
  }
  // The control stays down for the whole time of the press motion, also after a fast tap, and
  // also when the tap changes the set of the rail. Then it comes back: on the spring for a tap.
  const release = (tap = false) => {
    const control = held
    held = undefined
    if (!control) return
    const back = () => {
      control.removeAttribute('data-down')
      if (tap) spring(control)
    }
    const rest = PRESS_TIME - (performance.now() - downAt)
    if (rest > 0) later(rest, back)
    else back()
  }
  const down = (event: PointerEvent) => {
    // A press that starts while a context menu is open only closes the menu.
    const menu = host.machine?.contextGroup !== undefined
    start = { x: event.clientX, y: event.clientY, menu }
    release()
    held = host.controlFor(event)?.control
    held?.setAttribute('data-down', '')
    downAt = performance.now()
  }
  const up = (event: PointerEvent) => {
    const from = start
    start = undefined
    const { clientX: x, clientY: y } = event
    const tap = from !== undefined && Math.hypot(x - from.x, y - from.y) <= TAP_SLOP
    // A tap outside an open context menu closes it, and does no more. A touch in the strip
    // sends no click, so the menu's own dismiss layer does not see it.
    const machine = host.machine
    const menu = host.overlay?.querySelector('[data-jn-rail-menu]')
    const onMenu = menu && inside(menu.getBoundingClientRect(), x, y)
    const outside = tap && from.menu && !onMenu
    release(tap && !outside)
    if (outside) {
      if (machine?.contextGroup !== undefined) machine.close()
      return
    }
    const found = tap ? host.controlFor(event) : undefined
    if (found?.inStrip) clickAt(found.control, event, view)
  }
  const cancel = () => release()
  const click = (event: MouseEvent) => {
    if (!(event.target instanceof Element)) return
    host.pressed(event.target.closest('button, a, [role="button"], [role="tab"]') ?? undefined)
  }
  // A drag that starts in the strip has <html> as its target, and would pull the document.
  const move = (event: TouchEvent) => {
    const { target } = event
    if (
      host.layout === 'rail' &&
      (target === document.documentElement || target === document.body)
    ) {
      event.preventDefault()
    }
  }
  // The document must not move: if a drag moves it, it goes back at once.
  const scroll = () => {
    if (host.layout !== 'rail' || !view) return
    const home = homeOf(host.posture)
    if (view.scrollX !== home || view.scrollY !== 0) view.scrollTo(home, 0)
  }
  document.addEventListener('pointerdown', down, true)
  document.addEventListener('pointerup', up, true)
  document.addEventListener('pointercancel', cancel, true)
  document.addEventListener('click', click, true)
  document.addEventListener('touchmove', move, { passive: false })
  view?.addEventListener('scroll', scroll)
  return () => {
    document.removeEventListener('pointerdown', down, true)
    document.removeEventListener('pointerup', up, true)
    document.removeEventListener('pointercancel', cancel, true)
    document.removeEventListener('click', click, true)
    document.removeEventListener('touchmove', move)
    view?.removeEventListener('scroll', scroll)
  }
}

/** The part of a video or an image that the mirror draws: `drawImage`'s source rectangle. */
export interface MirrorCropInput {
  /** The size of the media itself: `videoWidth` and `videoHeight`. */
  mediaWidth: number
  mediaHeight: number
  /** The size of the box that shows it with `object-fit: cover`. */
  boxWidth: number
  boxHeight: number
  /** The width of the strip, and its side. */
  strip: number
  side: 'left' | 'right'
}

/**
 * The slice of the media that is at the page's edge, as wide as the strip, in the media's own
 * pixels: `[x, y, width, height]`. It is the crop of an `object-fit: cover` box (the media
 * scaled to cover the box, in its middle), and of that the last `strip` px for a strip at the
 * right, or the first for a strip at the left.
 */
export function mirrorCrop(input: MirrorCropInput): [number, number, number, number] {
  const { mediaWidth, mediaHeight, boxWidth, boxHeight, strip, side } = input
  const scale = Math.max(boxWidth / mediaWidth, boxHeight / mediaHeight)
  const offsetX = (boxWidth - mediaWidth * scale) / 2
  const offsetY = (boxHeight - mediaHeight * scale) / 2
  const edge = side === 'left' ? 0 : boxWidth - strip
  return [(edge - offsetX) / scale, -offsetY / scale, strip / scale, boxHeight / scale]
}

/** The canvas has half the pixels of the strip each way: the rail blurs it. */
const MIRROR_RESOLUTION = 0.5

/** The size of the picture in a video or an image. */
const mediaSize = (source: HTMLVideoElement | HTMLImageElement): [width: number, height: number] =>
  source instanceof HTMLVideoElement
    ? [source.videoWidth, source.videoHeight]
    : [source.naturalWidth, source.naturalHeight]

/**
 * Draws the edge of a live `<video>` (30 times a second at most) or of an `<img>` (once, when it
 * loads) into a `<canvas>` in the mirror `box`, turned over. The frame loop runs only while the
 * video has frames and shows, and at one frame each second with reduced motion. It reads the
 * video and never stops its stream: the app owns it. Returns what stops the loop.
 *
 * shortcut: a timer looks each 250 ms for a video that does not show (`checkVisibility`); use an
 * `IntersectionObserver` if that timer shows in a profile.
 *
 * shortcut: the source must cover the page to its edge with `object-fit: cover`; other fits
 * draw the same crop.
 */
export function mirrorMedia(
  root: HTMLElement,
  box: HTMLElement,
  source: HTMLVideoElement | HTMLImageElement,
): () => void {
  const view = root.ownerDocument.defaultView
  const canvas = document.createElement('canvas')
  canvas.setAttribute('data-jn-shell-mirror-media', '')
  box.append(canvas)
  const video = source instanceof HTMLVideoElement ? source : undefined
  let frame: number | undefined
  let timer: ReturnType<typeof setTimeout> | undefined

  const draw = (): boolean => {
    const [mediaWidth, mediaHeight] = mediaSize(source)
    const strip = box.clientWidth
    const context = canvas.getContext('2d')
    if (!mediaWidth || !mediaHeight || !strip || !context) return false
    const width = Math.round(strip * MIRROR_RESOLUTION)
    const height = Math.round(box.clientHeight * MIRROR_RESOLUTION)
    if (canvas.width !== width || canvas.height !== height) {
      canvas.width = width
      canvas.height = height
    }
    const crop = mirrorCrop({
      mediaWidth,
      mediaHeight,
      boxWidth: source.clientWidth,
      boxHeight: source.clientHeight,
      strip,
      side: root.getAttribute('data-strip-side') === 'left' ? 'left' : 'right',
    })
    // Turned over: the edge of the page is the edge of the strip beside it.
    context.setTransform(-1, 0, 0, 1, width, 0)
    context.drawImage(source, ...crop, 0, 0, width, height)
    return true
  }
  const stop = () => {
    if (frame !== undefined) view?.cancelAnimationFrame(frame)
    clearTimeout(timer)
    frame = timer = undefined
  }
  // A source with no box, or one that is hidden, has no edge to draw.
  const shows = () =>
    source.clientWidth > 0 &&
    source.clientHeight > 0 &&
    (source.checkVisibility?.({ visibilityProperty: true }) ?? true)
  let drawn = -Infinity
  const loop = (now = view?.performance.now() ?? 0) => {
    stop()
    if (video && !video.videoWidth) return
    // The frame loop stops while the source does not show: a slow timer looks for it again.
    if (!shows()) {
      timer = setTimeout(loop, MIRROR_MEDIA_SLEEP)
      return
    }
    // The rail blurs the picture, so half the frames of the screen are sufficient.
    if (now - drawn >= 1000 / MIRROR_MEDIA_RATE - 2) {
      drawn = now
      // A video with no frames ends the loop: `loadedmetadata` starts it again.
      if (!draw() || !video) return
    }
    if (view?.matchMedia('(prefers-reduced-motion: reduce)').matches) timer = setTimeout(loop, 1000)
    else frame = view?.requestAnimationFrame(loop)
  }
  const events = video ? ['loadedmetadata', 'playing', 'emptied'] : ['load']
  const start = () => loop()
  for (const event of events) source.addEventListener(event, start)
  loop()
  return () => {
    for (const event of events) source.removeEventListener(event, start)
    stop()
  }
}

export interface MirrorOptions {
  /**
   * Whether the first copy waits until nothing moves in the shell. The mirror of a surface that
   * opens gives `true`: the copy is not in the task of the tap, nor in the frames of the motion.
   */
  atRest?: boolean
}

/** How long the mirror waits after a change of the content before it copies it again. */
const MIRROR_DELAY = 250
/**
 * Attributes that change with focus, hover or a press and do not alter what the strip shows: a
 * change of one of them makes no new copy.
 */
const MIRROR_IGNORES = new Set([
  'tabindex',
  'aria-activedescendant',
  'data-down',
  'data-keep',
  'data-enter',
  'data-highlighted',
  'data-focus',
  'data-focused',
  'data-focus-visible',
  'data-hover',
  'data-hovered',
  'data-pressed',
])
/** The most frames that the mirror of a video draws in a second. */
const MIRROR_MEDIA_RATE = 30
/** How frequently the mirror looks again for a video that does not show. */
const MIRROR_MEDIA_SLEEP = 250

/** Whether a motion with an end runs in `root`: not a loop, and not a scroll timeline. */
export function shellMoves(root: HTMLElement): boolean {
  return root.getAnimations({ subtree: true }).some(animation => {
    const end = animation.effect?.getComputedTiming().endTime
    return (
      animation.playState === 'running' &&
      animation.timeline === root.ownerDocument.timeline &&
      Number.isFinite(Number(end))
    )
  })
}
/** The most time that `atRest` waits: a motion that does not end must not hold the app. */
const REST_LIMIT = 1000

/** The transitions and the animations of the style sheet that run in `root`, and have an end. */
function styleMotions(root: HTMLElement): Animation[] {
  return root.getAnimations({ subtree: true }).filter(animation => {
    const end = animation.effect?.getComputedTiming().endTime
    return (
      (animation instanceof CSSTransition || animation instanceof CSSAnimation) &&
      animation.playState !== 'finished' &&
      animation.timeline === root.ownerDocument.timeline &&
      Number.isFinite(Number(end))
    )
  })
}
/** What makes a copied node active or possible to reach. Nothing here is a style hook. */
const MIRROR_REMOVES = ['tabindex', 'autofocus', 'name', 'contenteditable']
const TIMELINE = '--jn-shell-scroll'

/** Takes off a copied element what must be on the content only. */
function cleanCopy(node: Element): void {
  for (const name of MIRROR_REMOVES) node.removeAttribute(name)
  // The harnesses and the hit test of the rail must find the content, not its copy.
  for (const { name } of Array.from(node.attributes)) {
    if (name.startsWith('data-test-jn') || name.startsWith('data-jn-rail')) {
      node.removeAttribute(name)
    }
  }
}

function mirrorPart(name: string): HTMLElement {
  const element = document.createElement('div')
  element.setAttribute(`data-jn-shell-mirror${name}`, '')
  return element
}

/** The box of a mirror in the shell, with the part in it that turns the picture over. */
function mirrorBox(root: HTMLElement): { box: HTMLElement; flip: HTMLElement } {
  const box = mirrorPart('')
  const flip = mirrorPart('-flip')
  box.setAttribute('aria-hidden', 'true')
  box.inert = true
  box.append(flip)
  // After the content in the document: a lookup by id finds the content first.
  root.append(box)
  return { box, flip }
}

/** Moves the copy with the content, or tells its scroll timeline how far the content can go. */
function followScroll(copy: HTMLElement, content: HTMLElement, timeline: boolean): void {
  if (timeline) {
    const travel = String(content.scrollHeight - content.clientHeight)
    copy.style.setProperty('--jn-shell-mirror-travel', travel)
  } else copy.style.setProperty('transform', `translateY(${-content.scrollTop}px)`)
}

/** Whether a change of the content shows in its mirror. */
function alters({ type, target, attributeName, oldValue }: MutationRecord): boolean {
  if (type !== 'attributes') return true
  const name = attributeName ?? ''
  return !MIRROR_IGNORES.has(name) && (target as Element).getAttribute(name) !== oldValue
}

/** Calls `changed` when what a mirror shows of `from` changes. */
function watchContent(from: Element, changed: () => void): MutationObserver {
  const observer = new MutationObserver(mutations => {
    if (mutations.some(alters)) changed()
  })
  observer.observe(from, {
    childList: true,
    subtree: true,
    characterData: true,
    attributes: true,
    attributeOldValue: true,
  })
  return observer
}

/**
 * The mirror rail: a copy of the content in a box in the strip, turned over at the page's edge.
 * Only real content of the document paints in the strip (not a fixed element, and not
 * `-webkit-box-reflect`), so the mirror is a deep clone of the children of `content`, after the
 * content in the document. It keeps each id and class, so it lays out as the content does. It is
 * `inert`, hidden from assistive technology, and takes no pointer. It moves with the scroll of
 * `content` on a CSS scroll timeline (on the scroll event where the browser has none), and it
 * is made again 250 ms after the content changes. A change of an attribute that only follows
 * focus, hover or a press (`MIRROR_IGNORES`) makes no new copy, and the copy waits while a
 * surface or a control of the shell moves. Returns what removes it.
 *
 * With a `source`, the mirror shows that element in place of the content. A `<video>` or an
 * `<img>` is drawn into a `<canvas>` (see `mirrorMedia`): a clone of a video does not play, and
 * on iOS a second video with the same stream stays black. Another element is cloned.
 *
 * shortcut: a second copy of the content's DOM, made again on each change; a cloned `<canvas>`
 * is blank. Give a simpler element as `source` for such content, and replace this when WebKit
 * can paint an element in the strip.
 */
export function mirrorContent(
  root: HTMLElement,
  content: HTMLElement,
  source?: Element,
  { atRest = false }: MirrorOptions = {},
): () => void {
  const { box, flip } = mirrorBox(root)
  if (source instanceof HTMLVideoElement || source instanceof HTMLImageElement) {
    const stop = mirrorMedia(root, box, source)
    return () => {
      stop()
      box.remove()
    }
  }

  const copy = mirrorPart('-copy')
  flip.append(copy)
  const from = source ?? content
  const timeline = globalThis.CSS?.supports('animation-timeline: scroll()') ?? false
  const follow = () => followScroll(copy, content, timeline)
  const clone = () => {
    // The copy has the padding of the scroll box, so each child is where the content has it.
    copy.style.setProperty('padding', source ? '0' : getComputedStyle(content).padding)
    const nodes = source ? [source] : Array.from(content.children)
    copy.replaceChildren(...nodes.map(node => node.cloneNode(true)))
    for (const node of copy.querySelectorAll('*')) cleanCopy(node)
    follow()
  }
  // With no scroll timeline the script moves the copy: it is its own layer only while it moves.
  let rest: ReturnType<typeof setTimeout> | undefined
  const scrolled = () => {
    copy.style.setProperty('will-change', 'transform')
    follow()
    clearTimeout(rest)
    rest = setTimeout(() => copy.style.removeProperty('will-change'), MIRROR_DELAY)
  }
  // Before the observer starts: the style of the content is not a change of the content.
  if (timeline) {
    copy.setAttribute('data-timeline', '')
    content.style.setProperty('scroll-timeline', `${TIMELINE} block`)
  }
  let timer: ReturnType<typeof setTimeout> | undefined
  // The copy is work on the main thread: it waits while a surface or a control moves.
  const cloneAtRest = () => {
    if (shellMoves(root)) timer = setTimeout(cloneAtRest, MIRROR_DELAY)
    else clone()
  }
  const observer = watchContent(from, () => {
    clearTimeout(timer)
    timer = setTimeout(cloneAtRest, MIRROR_DELAY)
  })
  const resized = new ResizeObserver(follow)
  resized.observe(content)
  if (!timeline) content.addEventListener('scroll', scrolled, { passive: true })
  if (atRest) timer = setTimeout(cloneAtRest, MIRROR_DELAY)
  else clone()
  return () => {
    clearTimeout(timer)
    clearTimeout(rest)
    observer.disconnect()
    resized.disconnect()
    content.style.removeProperty('scroll-timeline')
    content.removeEventListener('scroll', scrolled)
    box.remove()
  }
}

/**
 * The mirror for a source that is a selector in the shell. The element can come and go while
 * the content is open (the video of a camera that starts later), so the mirror is made again
 * when the selector finds another element. With no element, it shows the content.
 */
export function mirrorSelector(
  root: HTMLElement,
  content: HTMLElement,
  selector: string,
  options: MirrorOptions = {},
): () => void {
  let found = root.querySelector(`:scope ${selector}:not([data-jn-shell-mirror] *)`)
  let stop = mirrorContent(root, content, found ?? undefined, options)
  const observer = new MutationObserver(() => {
    const next = root.querySelector(`:scope ${selector}:not([data-jn-shell-mirror] *)`)
    if (next === found) return
    found = next
    stop()
    stop = mirrorContent(root, content, next ?? undefined)
  })
  observer.observe(content, { childList: true, subtree: true })
  return () => {
    observer.disconnect()
    stop()
  }
}

// ----- The rail ------------------------------------------------------------------------------

/** What makes two controls the same thing: a key, else the name. */
const keyOf = (control: Element) =>
  `${control.matches('[data-jn-rail-action]') ? '!' : ''}${
    control.getAttribute('data-rail-key') ??
    control.getAttribute('aria-label') ??
    (control.textContent ?? '').trim()
  }`

const middle = (control: Element) => {
  const box = control.getBoundingClientRect()
  return [box.left + box.width / 2, box.top + box.height / 2] as const
}

/** The controls of a set, in order: a button of a group is a part of its group. */
const controlsOf = (rail: HTMLElement, set: string) =>
  Array.from(
    rail.querySelectorAll<HTMLElement>(`[data-jn-rail-set="${set}"] :is(${RAIL_CONTROLS})`),
  ).filter(control => !control.parentElement?.closest('[data-jn-rail-group], [data-jn-rail-tabs]'))

/** Marks each control that is the same thing in the same place in two sets. */
function keepSame(rail: HTMLElement, was: string, set: string): void {
  // Each read before the first write: one layout for the two sets, and no more.
  const places = (name: string) =>
    controlsOf(rail, name).map(control => [control, keyOf(control), ...middle(control)] as const)
  const next = places(set)
  for (const [a, key, ax, ay] of places(was)) {
    for (const [b, other, bx, by] of next) {
      if (key !== other || Math.abs(ax - bx) >= 2 || Math.abs(ay - by) >= 2) continue
      a.setAttribute('data-keep', '')
      b.setAttribute('data-keep', '')
    }
  }
}

/**
 * A control that came in this render has no style yet. `data-enter` gives it a start
 * (`@starting-style`), so it comes in with no layout between two writes. A control that comes
 * later into a set that shows has no `data-enter`, and does not move.
 */
function enter(rail: HTMLElement, controls: readonly HTMLElement[]): void {
  for (const control of controls) control.setAttribute('data-enter', '')
  // It has done its work after the first frame. A control that shows again later (Back and
  // the menu button change places) must not grow.
  const view = rail.ownerDocument.defaultView
  view?.requestAnimationFrame(() =>
    view.requestAnimationFrame(() => {
      for (const control of controls) control.removeAttribute('data-enter')
    }),
  )
}

/**
 * Shows one set of the rail: `{{railSets "main"}}` on the rail. On a change, a control that is
 * the same thing in the same place in both sets keeps its place (`data-keep`), so only the
 * others go and come. The style sheet has the numbers of the motion (`--jn-rail-set-*`).
 */
export class railSets extends Modifier<{ Element: HTMLElement; Args: { Positional: [string] } }> {
  #was: string | undefined

  override modify(rail: HTMLElement, [set]: [string]): void {
    const was = this.#was
    this.#was = set
    if (was !== undefined && was !== set) {
      for (const kept of rail.querySelectorAll('[data-keep]')) kept.removeAttribute('data-keep')
      keepSame(rail, was, set)
      enter(rail, controlsOf(rail, set))
    }
    for (const element of rail.querySelectorAll('[data-jn-rail-set]')) {
      element.toggleAttribute('data-on', element.getAttribute('data-jn-rail-set') === set)
    }
  }
}

/**
 * The work of the tabs of the rail: `{{railTabs}}` on a `RailTabs`. It tells the mark where the
 * chosen tab is (`--jn-rail-tab-at`, its place in the order), so the style sheet moves one mark
 * with a transform. A press on the tab that is already chosen sends the stack that shows to its
 * first page. A press on a locked tab (`data-locked`) chooses nothing.
 */
export class railTabs extends Modifier<{ Element: HTMLElement }> {
  #element: HTMLElement | undefined

  override modify(element: HTMLElement): void {
    if (this.#element) return
    this.#element = element
    const tabs = () => Array.from(element.querySelectorAll('[role="tab"]'))
    const mark = () => {
      const at = tabs().findIndex(tab => tab.getAttribute('aria-selected') === 'true')
      element.toggleAttribute('data-marked', at >= 0)
      if (at >= 0) element.style.setProperty('--jn-rail-tab-at', String(at))
    }
    // The chosen tab can change with no argument of this modifier: the tabs own their value.
    const observer = new MutationObserver(mark)
    observer.observe(element, {
      subtree: true,
      childList: true,
      attributes: true,
      attributeFilter: ['aria-selected'],
    })
    // A tab is chosen when the press starts (`mousedown`, or a key), before its click. So the
    // tab that was chosen is read at the start of the press, before the tab gets the event.
    const chosen = () => tabs().find(tab => tab.getAttribute('aria-selected') === 'true')
    let before: Element | undefined
    // A locked tab (`data-locked`) is not chosen: the tab does not get the press. The arrow
    // keys still move focus to it and past it, and its click tells the app (`@onLocked`).
    const start = (event: Event) => {
      const locked = (event.target as Element).closest('[role="tab"][data-locked]')
      const moves = event instanceof KeyboardEvent && event.key !== ' ' && event.key !== 'Enter'
      if (locked && !moves) event.stopPropagation()
      else before = chosen()
    }
    // The tabs of a surface (the steps of a modal) are not the sections of the page.
    const press = (event: Event) => {
      const tab = (event.target as Element).closest('[role="tab"]')
      const was = before ?? chosen()
      before = undefined
      const ofSurface = element.closest(
        '[data-jn-shell-surface], [data-jn-rail-set]:not([data-jn-rail-set="main"])',
      )
      if (tab?.hasAttribute('data-locked')) return
      if (tab && tab === was && !ofSurface) provided(element, ShellHost)?.shell?.stack?.toRoot()
    }
    element.addEventListener('mousedown', start, true)
    element.addEventListener('keydown', start, true)
    element.addEventListener('click', press)
    registerDestructor(this, () => {
      observer.disconnect()
      element.removeEventListener('mousedown', start, true)
      element.removeEventListener('keydown', start, true)
      element.removeEventListener('click', press)
    })
    mark()
  }
}

interface ShellContextMenuSignature {
  Element: HTMLElement
  Args: {
    Positional: [host: ShellHost | undefined, group: Element | undefined, open: boolean]
  }
}

/** The space a context menu keeps to the edge of the screen. */
const MENU_MARGIN = 8
/** How far the glass of a context menu can go past its box while it grows. */
const MENU_OVER = 48
/** How long the group stays hidden after its menu starts to close: the menu is on it till then. */
const MENU_GROUP_BACK = 150

/**
 * The box of a group in the holder of its menu, and the room there, in the numbers of the
 * layout: a rectangle of the screen is not in them when an ancestor has a scale (the test
 * container has one).
 */
function measureGroup(menu: HTMLElement, group: HTMLElement) {
  const holder = menu.offsetParent
  const view = menu.ownerDocument.defaultView
  const base =
    holder?.getBoundingClientRect() ?? new DOMRect(0, 0, view?.innerWidth, view?.innerHeight)
  const scale =
    holder instanceof HTMLElement && holder.offsetWidth ? base.width / holder.offsetWidth : 1
  const box = group.getBoundingClientRect()
  return {
    from: {
      left: (box.left - base.left) / scale,
      top: (box.top - base.top) / scale,
      width: box.width / scale,
      height: box.height / scale,
    },
    room: { width: base.width / scale, height: base.height / scale },
  }
}

/**
 * Puts a context menu in the place of its group: `{{shellContextMenu host group open}}` on the
 * menu. The menu has its final box, and its glass starts as the group (its box and its round
 * corners) and grows on the spring into the shape of the menu, with `clip-path`. It keeps the
 * top of the group and its outer edge, so a menu of the rail starts in the strip and grows into
 * the page. The group does not show while its menu is open. The menu closes back into the
 * group: its style sheet reads `--jn-from-*`.
 */
export class shellContextMenu extends Modifier<ShellContextMenuSignature> {
  #placed = false
  #group: HTMLElement | undefined

  override modify(
    menu: HTMLElement,
    [host, group, open]: ShellContextMenuSignature['Args']['Positional'],
  ): void {
    if (!open) return this.#back()
    if (this.#placed || !(group instanceof HTMLElement)) return
    this.#placed = true
    this.#group = group
    registerDestructor(this, () => group.style.removeProperty('visibility'))

    const { from, room } = measureGroup(menu, group)
    const rail = host?.layout === 'rail'
    // The page starts after the strip when the strip is at the left.
    const pageLeft = rail && host.posture.stripSide === 'left' ? host.posture.strip : 0
    const pageWidth = rail ? host.posture.pageWidth : room.width
    // The rows have the width of the open menu from the start, so they give its size now.
    const rows = menu.firstElementChild as HTMLElement
    const width = rows.offsetWidth
    const height = rows.offsetHeight
    const atRight = from.left + from.width / 2 - pageLeft > pageWidth / 2
    const left = atRight
      ? Math.max(pageLeft + MENU_MARGIN, from.left + from.width - width)
      : from.left
    const top = Math.max(MENU_MARGIN, Math.min(from.top, room.height - height - MENU_MARGIN))
    const put = (name: string, value: number) => menu.style.setProperty(name, `${value}px`)
    // The menu has its final box from the start. Its glass is larger by `MENU_OVER` on each
    // side and is cut to the box of the group (`clip-path: inset()`), so its edge can go past
    // the menu on the spring. These are the cuts of the glass at the start.
    put('--jn-rail-menu-over', MENU_OVER)
    put('--jn-from-top', from.top - top + MENU_OVER)
    put('--jn-from-left', from.left - left + MENU_OVER)
    put('--jn-from-right', left + width - (from.left + from.width) + MENU_OVER)
    put('--jn-from-bottom', top + height - (from.top + from.height) + MENU_OVER)
    put('--jn-from-radius', Math.min(from.width, from.height) / 2)
    put('left', left)
    put('top', top)
    put('width', width)
    put('height', height)
    group.style.setProperty('visibility', 'hidden')
  }

  #back(): void {
    const group = this.#group
    this.#group = undefined
    if (group) later(MENU_GROUP_BACK, () => group.style.removeProperty('visibility'))
  }
}

interface ShellSurfaceSyncSignature {
  Element: HTMLElement
  Args: { Positional: [host: ShellHost, surface: ShellOpenSurface, open: boolean] }
}

/** Keeps the machine in step with a surface's element: it opens with it and closes with it. */
export class shellSurfaceSync extends Modifier<ShellSurfaceSyncSignature> {
  #open: boolean | undefined

  override modify(
    element: HTMLElement,
    [host, surface, open]: ShellSurfaceSyncSignature['Args']['Positional'],
  ): void {
    if (this.#open === undefined) registerDestructor(this, () => host.close(surface))
    if (open === this.#open) return
    this.#open = open
    afterRender(() => (open ? host.open(surface, element) : host.close(surface)))
  }
}

interface ShellSurfaceFocusSignature {
  Element: HTMLElement
  Args: { Positional: [shows: boolean, trapped: boolean] }
}

/**
 * The focus scope of a surface, for the time that it shows: `{{shellSurfaceFocus shows trapped}}`.
 * Focus moves in when the surface shows, and goes back when it is gone. A surface that stays
 * rendered while it is closed has no scope then.
 */
export class shellSurfaceFocus extends Modifier<ShellSurfaceFocusSignature> {
  #scope: FocusScopeHandle | undefined
  #registered = false

  override modify(element: HTMLElement, [shows, trapped]: [boolean, boolean]): void {
    if (!this.#registered) {
      this.#registered = true
      registerDestructor(this, () => this.#scope?.destroy())
    }
    if (shows === (this.#scope !== undefined)) return
    if (shows) this.#scope = createFocusScope(element, { trapped, loop: trapped })
    else {
      this.#scope?.destroy()
      this.#scope = undefined
    }
  }
}

interface ShellCaptureSignature {
  Element: Element
  Args: { Positional: [capturing: boolean, kind?: ShellCaptureKind] }
}

/**
 * Tells the shell around the element that the app captures: `{{shellCapture this.stream}}` on
 * the element of a camera or a recorder. With no shell around it, it does nothing.
 */
export class shellCapture extends Modifier<ShellCaptureSignature> {
  #capturing = false

  override modify(element: Element, [capturing, kind]: [boolean, ShellCaptureKind?]): void {
    const host = () => provided(element, ShellHost)
    if (capturing === this.#capturing) return
    this.#capturing = capturing
    if (capturing) {
      registerDestructor(this, () => {
        const shell = host()?.shell
        if (!this.#capturing || !shell) return
        shell.captureSource = undefined
        shell.captureStopped()
      })
    }
    afterRender(() => {
      const shell = host()?.shell
      if (!shell) return
      // The mirror rail shows the live video itself: a copy of a video does not play.
      shell.captureSource = capturing ? (element.querySelector('video') ?? undefined) : undefined
      if (capturing) shell.captureStarted(kind)
      else shell.captureStopped()
    })
  }
}
