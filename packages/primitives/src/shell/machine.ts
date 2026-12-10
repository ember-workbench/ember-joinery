// The app shell as a Switchyard chart, with no DOM: what is open, and the splash. The app sends
// events and listens for the emits; the machine does no work itself.
import { tracked } from '@glimmer/tracking'
import { Machine, region, State, transition } from '@switchyard-ts/core'
import { machine } from '@switchyard-ts/ember'
import type { DevicePosture } from '../device-posture.ts'

/** What is on top in the content of the shell. */
export class ShellContentState extends State {
  declare private readonly brand: never
  /** Nothing is open: the page shows. */
  static Page = ShellContentState.of('page')
  /** The app menu is open. Closed with a rail it is full bleed and has its own rail set. */
  static Menu = ShellContentState.of('menu')
  /** A sheet covers the page only. The rail stays and still works. */
  static Sheet = ShellContentState.of('sheet')
  /** A take-over covers the whole screen. There is no rail. */
  static TakeOver = ShellContentState.of('takeOver')
  /** A modal covers the page and puts its own set in the rail. */
  static Modal = ShellContentState.of('modal')
}

/** What is open on top of the content. */
export class ShellOverlayState extends State {
  declare private readonly brand: never
  /** No context menu is open. */
  static None = ShellOverlayState.of('none')
  /** A context menu takes the place of its group. It is on top of all content. */
  static ContextMenu = ShellOverlayState.of('contextMenu')
}

/** The splash that covers the screen at launch. */
export class ShellSplashState extends State {
  declare private readonly brand: never
  /** The splash covers the whole screen until the app is ready. */
  static Showing = ShellSplashState.of('showing')
  /** The app is ready: the splash is gone. */
  static Gone = ShellSplashState.of('gone')
}

/** Whether the app itself uses the camera, the microphone or the screen. */
export class ShellCaptureState extends State {
  declare private readonly brand: never
  /** The app captures nothing: the island has its usual size. */
  static Idle = ShellCaptureState.of('idle')
  /** The app captures: the system makes the island larger, and the shell leaves room for it. */
  static Capturing = ShellCaptureState.of('capturing')
}

/** What the app captures. */
export type ShellCaptureKind = 'camera' | 'microphone' | 'screen'

/**
 * The extra room at the top of the controls while the app captures. A page cannot see the island
 * get larger, but the app knows when it turns the camera or the microphone on.
 *
 * shortcut: one measured number (open in landscape: the system area ends at about 160 px, not
 * 100 px) used for each posture; measure it again for the closed postures.
 */
export const ISLAND_ROOM = 52

/** A surface that opens in the content. */
export type ShellSurface = 'menu' | 'sheet' | 'takeOver' | 'modal'

/** The set of buttons that the rail shows. `none`: there is no rail. */
export type ShellRailSet = 'main' | 'menu' | 'modal' | 'none'

const OPEN = [
  ShellContentState.Menu,
  ShellContentState.Sheet,
  ShellContentState.TakeOver,
  ShellContentState.Modal,
]

/**
 * The lab's stack as a chart. Switchyard has no stack, so `content` is the surface on top and
 * `stack` holds each open surface, the last on top. A surface that opens goes on the stack;
 * `close()` goes back one level. A context menu is the `overlay`: `close()` closes it first, and
 * nothing opens in the content while it is open.
 *
 * A surface cannot open on itself: a menu does not open while a menu is on top. But a kind that
 * is lower in the stack can open again (menu, then modal, then menu), and `stack` then has it
 * two times.
 *
 * `railSet` and `chrome` are getters, not regions: each is a pure function of `stack` and
 * `posture`, and a region would keep a second copy of that answer.
 */
export class ShellMachine extends Machine<{
  content: ShellContentState
  overlay: ShellOverlayState
  splash: ShellSplashState
  capture: ShellCaptureState
}> {
  @region(ShellContentState) declare content: ShellContentState
  @region(ShellOverlayState) declare overlay: ShellOverlayState
  @region(ShellSplashState) declare splash: ShellSplashState
  @region(ShellCaptureState) declare capture: ShellCaptureState

  /** The last measure of the device, or `undefined` before the first. */
  @tracked posture: DevicePosture | undefined
  /** Each open surface, the last on top. `content` is its last, or the page. */
  @tracked stack: readonly ShellSurface[] = []
  /** The group whose context menu is open, or `undefined`. */
  @tracked contextGroup: string | undefined
  /** What the app captures, or `undefined` while it captures nothing. */
  @tracked captureKind: ShellCaptureKind | undefined

  /** The open surfaces under the one on top, the lowest first. */
  get under(): readonly ShellSurface[] {
    return this.stack.slice(0, -1)
  }

  /** Where the controls go. Floating before the first measure. */
  get chrome(): DevicePosture['chrome'] {
    return this.posture?.chrome ?? 'floating'
  }

  /**
   * The set of the rail: that of the highest open surface that has one, else the page's. A menu
   * has a set only closed with a rail, where it is full bleed. A sheet has none.
   */
  get railSet(): ShellRailSet {
    const posture = this.posture?.posture
    const menuHasSet =
      this.chrome === 'rail' && (posture === 'closedPortrait' || posture === 'closedLandscape')
    let set: ShellRailSet = 'main'
    for (const surface of this.stack) {
      if (surface === 'modal') set = 'modal'
      else if (surface === 'takeOver') set = 'none'
      else if (surface === 'menu' && menuHasSet) set = 'menu'
    }
    return set
  }

  /**
   * The extra room for the larger island: `ISLAND_ROOM` while the installed app captures, else 0.
   * Each installed posture gets it, also open in portrait, where the island is in the row of the
   * floating controls. A browser tab gets 0: the browser's own bar is there.
   */
  get islandRoom(): number {
    return this.captureKind !== undefined && this.posture?.host === 'installed' ? ISLAND_ROOM : 0
  }

  /** Where the first button of the rail starts, with the room for the island. 0 before the first measure. */
  get railTop(): number {
    return (this.posture?.railTop ?? 0) + this.islandRoom
  }

  // ----- Guards ----------------------------------------------------------------------------

  get noContextMenu(): boolean {
    return this.contextGroup === undefined
  }

  /** What `close()` goes back to in the content, or `undefined` when it closes a context menu. */
  get closesTo(): ShellSurface | 'page' | undefined {
    return this.noContextMenu ? (this.stack.at(-2) ?? 'page') : undefined
  }

  get closesToPage(): boolean {
    return this.closesTo === 'page'
  }

  get closesToMenu(): boolean {
    return this.closesTo === 'menu'
  }

  get closesToSheet(): boolean {
    return this.closesTo === 'sheet'
  }

  get closesToTakeOver(): boolean {
    return this.closesTo === 'takeOver'
  }

  get closesToModal(): boolean {
    return this.closesTo === 'modal'
  }

  // ----- Emits: the app does the work ------------------------------------------------------

  /** A surface opened: `{ surface, groupId }`. The app animates it in and moves the focus. */
  surfaceOpened() {}

  /** The top surface closed: `{ surface }`. The app animates it out and restores the focus. */
  surfaceClosed() {}

  /** The rail must show another set: `{ railSet, was }`. */
  railSetChanged() {}

  /** A row was picked: `{ surface, itemId }`. Its surface closes after this. */
  itemPicked() {}

  /** The room for the island changed: `{ room, was }`. The app moves its top controls. */
  islandRoomChanged() {}

  // ----- Events ----------------------------------------------------------------------------

  /** The app opened its menu. */
  @transition({
    from: [
      ShellContentState.Page,
      ShellContentState.Sheet,
      ShellContentState.TakeOver,
      ShellContentState.Modal,
    ],
    to: ShellContentState.Menu,
    guard: (m: ShellMachine) => m.noContextMenu,
  })
  openMenu() {
    this.#open('menu')
  }

  /** The app opened a sheet. */
  @transition({
    from: [
      ShellContentState.Page,
      ShellContentState.Menu,
      ShellContentState.TakeOver,
      ShellContentState.Modal,
    ],
    to: ShellContentState.Sheet,
    guard: (m: ShellMachine) => m.noContextMenu,
  })
  openSheet() {
    this.#open('sheet')
  }

  /** The app opened a take-over. */
  @transition({
    from: [
      ShellContentState.Page,
      ShellContentState.Menu,
      ShellContentState.Sheet,
      ShellContentState.Modal,
    ],
    to: ShellContentState.TakeOver,
    guard: (m: ShellMachine) => m.noContextMenu,
  })
  openTakeOver() {
    this.#open('takeOver')
  }

  /** The app opened a modal. */
  @transition({
    from: [
      ShellContentState.Page,
      ShellContentState.Menu,
      ShellContentState.Sheet,
      ShellContentState.TakeOver,
    ],
    to: ShellContentState.Modal,
    guard: (m: ShellMachine) => m.noContextMenu,
  })
  openModal() {
    this.#open('modal')
  }

  /** A group of the rail or the page opened its context menu. */
  @transition({ from: ShellOverlayState.None, to: ShellOverlayState.ContextMenu })
  openContextMenu(groupId: string) {
    this.contextGroup = groupId
    this.emit(this.surfaceOpened, { surface: 'contextMenu', groupId })
  }

  /** The top level closed: the context menu first, then the surface on top. */
  @transition({ from: ShellOverlayState.ContextMenu, to: ShellOverlayState.None })
  @transition({
    from: OPEN,
    to: ShellContentState.Page,
    guard: (m: ShellMachine) => m.closesToPage,
  })
  @transition({
    from: OPEN,
    to: ShellContentState.Menu,
    guard: (m: ShellMachine) => m.closesToMenu,
  })
  @transition({
    from: OPEN,
    to: ShellContentState.Sheet,
    guard: (m: ShellMachine) => m.closesToSheet,
  })
  @transition({
    from: OPEN,
    to: ShellContentState.TakeOver,
    guard: (m: ShellMachine) => m.closesToTakeOver,
  })
  @transition({
    from: OPEN,
    to: ShellContentState.Modal,
    guard: (m: ShellMachine) => m.closesToModal,
  })
  // On the page with nothing open, a close is not an error: it does nothing.
  @transition({ from: ShellContentState.Page, guard: (m: ShellMachine) => m.noContextMenu })
  close() {
    if (this.contextGroup !== undefined) {
      this.contextGroup = undefined
      this.emit(this.surfaceClosed, { surface: 'contextMenu' })
      return
    }
    const surface = this.stack.at(-1)
    if (!surface) return
    const was = this.railSet
    this.stack = this.under
    this.emit(this.surfaceClosed, { surface })
    this.#railSetFrom(was)
  }

  /** A row of the context menu or of the app menu was picked: that level closes. */
  @transition({ from: ShellOverlayState.ContextMenu })
  @transition({ from: ShellContentState.Menu, guard: (m: ShellMachine) => m.noContextMenu })
  pick(itemId: string) {
    this.emit(this.itemPicked, { surface: this.noContextMenu ? 'menu' : 'contextMenu', itemId })
    this.close()
  }

  /** The app is ready: the splash goes. */
  @transition({ from: ShellSplashState.Showing, to: ShellSplashState.Gone })
  ready() {}

  /** The device was measured again: a turn, a fold, or the page settled after launch. */
  // A transition with no source and no target enters the root again and resets each region, so
  // this names each state of one region as its source: the machine handles it in each state.
  @transition({ from: [ShellSplashState.Showing, ShellSplashState.Gone] })
  measured(posture: DevicePosture) {
    const was = this.railSet
    const room = this.islandRoom
    this.posture = posture
    this.#railSetFrom(was)
    this.#islandRoomFrom(room)
  }

  /** The app turned the camera, the microphone or a screen capture on. A second start only changes the kind. */
  @transition({ from: ShellCaptureState.Idle, to: ShellCaptureState.Capturing })
  @transition({ from: ShellCaptureState.Capturing })
  captureStarted(kind: ShellCaptureKind) {
    const room = this.islandRoom
    this.captureKind = kind
    this.#islandRoomFrom(room)
  }

  /** The app turned its capture off. While idle, this does nothing. */
  @transition({ from: ShellCaptureState.Capturing, to: ShellCaptureState.Idle })
  @transition({ from: ShellCaptureState.Idle })
  captureStopped() {
    const room = this.islandRoom
    this.captureKind = undefined
    this.#islandRoomFrom(room)
  }

  #open(surface: ShellSurface) {
    const was = this.railSet
    this.stack = [...this.stack, surface]
    this.emit(this.surfaceOpened, { surface })
    this.#railSetFrom(was)
  }

  #islandRoomFrom(was: number) {
    const room = this.islandRoom
    if (room !== was) this.emit(this.islandRoomChanged, { room, was })
  }

  #railSetFrom(was: ShellRailSet) {
    const railSet = this.railSet
    if (railSet !== was) this.emit(this.railSetChanged, { railSet, was })
  }
}

/** A started `ShellMachine`, stopped when `owner` is destroyed. */
export function shellMachine(owner: object): ShellMachine {
  return machine(owner, new ShellMachine())
}
