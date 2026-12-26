// A drawer's state and behaviour: vaul's Root, Content, Overlay and Handle (vaul 1.1.2, which
// shadcn/ui's Drawer is built on), as a DialogController with gestures. This file is bundled
// into @ember-joinery/primitives/drawer; it isn't a subpath of its own.
import { tracked } from '@glimmer/tracking'
import { waitForPromise } from '@ember/test-waiters'
import { ControllableState, type ControllableArgs } from '../controllable-state.ts'
import { isRTL } from '../direction.gts'
import type { FocusOutsideEvent, PointerDownOutsideEvent } from '../dismiss.ts'
import { part, type PartModifier } from '../part.ts'
import { DialogController, type DialogArgs } from '../-private/dialog.gts'
import { isNumber, isString } from '@sindresorhus/is'
import { drawerMachine, type DrawerMachine } from './machine.ts'

/** The edge of the screen a drawer comes in from. */
export type DrawerDirection = 'top' | 'bottom' | 'left' | 'right'

/**
 * Where a drawer can rest: a fraction of the screen (`0.5`, half of it), or a size in pixels as
 * a string (`'148px'`), as vaul's snap points.
 */
export type SnapPoint = number | string

/** What a Drawer takes: a Dialog's arguments, and vaul's. */
export type DrawerArgs = Omit<DialogArgs, 'slot'> &
  ControllableArgs<'activeSnapPoint', SnapPoint | null> & {
    /**
     * The edge it comes in from: `top`, `right`, `bottom` (the default) or `left`. Left and
     * right are the inline start and end, as Joinery's styles place them: right to left, a
     * `left` drawer is on the right, and drags and slides as one.
     */
    direction?: DrawerDirection
    /**
     * Whether a drag, a press outside, Escape, its close parts and its trigger can close it.
     * Default `true`. With `false`, only you close it, with `@open` or `setOpen`.
     */
    dismissible?: boolean
    /** Where it can rest, smallest first: fractions of the screen, or `'<n>px'` strings. */
    snapPoints?: readonly SnapPoint[]
    /** The snap point from which the overlay fades in. Default the last. */
    fadeFromIndex?: number
    /** Never skip a snap point on a fast swipe. Default `false`. */
    snapToSequentialPoint?: boolean
    /** How much of it, from 0 to 1, a drag must hide to close it. Default `0.25`. */
    closeThreshold?: number
    /** How long after its content scrolls it can't be dragged, in ms. Default `100`. */
    scrollLockTimeout?: number
    /** Only its Handle drags it. Default `false`. */
    handleOnly?: boolean
    /**
     * Scale the element marked `data-vaul-drawer-wrapper` (your app's root, say) back while it
     * is open, as iOS sheets do. Default `false`.
     */
    shouldScaleBackground?: boolean
    /** While the background is scaled, make `<body>` black behind it. Default `true`. */
    setBackgroundColorOnScale?: boolean
    /** Leave `<body>`'s styles alone. Default `false`. */
    noBodyStyles?: boolean
    /**
     * Move focus to its first focusable element when it opens, as a Dialog does. By default
     * focus goes to the drawer itself, so a phone's keyboard doesn't pop up for an input in it.
     */
    autoFocus?: boolean
    /**
     * While an input in it has focus and a phone's keyboard opens, resize it to stay in view.
     * Default `true`.
     */
    repositionInputs?: boolean
    /** With `repositionInputs`, shrink it rather than move it up. Default `false`. */
    fixed?: boolean
    /** Called as it is dragged, with how far (0 to 1) toward closed. */
    onDrag?: (event: PointerEvent, percentageDragged: number) => void
    /** Called when a drag lets go, with whether it stays open. */
    onRelease?: (event: PointerEvent, open: boolean) => void
    /** Called once it has finished opening or closing (its animation takes 500ms). */
    onAnimationEnd?: (open: boolean) => void
    /** The drawer this one is nested in: bound by the outer drawer's `Nested`. */
    parent?: DrawerController
  }

// vaul's constants.
const DURATION = 0.5
const EASE = 'cubic-bezier(0.32,0.72,0,1)'
const VELOCITY_THRESHOLD = 0.4
const CLOSE_THRESHOLD = 0.25
const SCROLL_LOCK_TIMEOUT = 100
const BORDER_RADIUS = 8
const NESTED_DISPLACEMENT = 16
const WINDOW_TOP_OFFSET = 26
const BACKGROUND_OFFSET = 'calc(env(safe-area-inset-top) + 14px)'

/** The class a drawer has while it is dragged. */
export const DRAG_CLASS = 'vaul-dragging'

/** The selectors vaul finds the background to scale by. */
const WRAPPER = '[data-vaul-drawer-wrapper], [vaul-drawer-wrapper]'

const transformTransition = `transform ${DURATION}s ${EASE}`
const opacityTransition = `opacity ${DURATION}s ${EASE}`

/** HTML input types that don't open a phone's keyboard. */
const NON_TEXT_INPUTS = new Set([
  'checkbox',
  'radio',
  'range',
  'color',
  'file',
  'image',
  'button',
  'submit',
  'reset',
])

export function isVertical(direction: DrawerDirection): boolean {
  return direction === 'top' || direction === 'bottom'
}

/** Whether an element opens a phone's keyboard when it has focus. */
function isInput(target: Element | null): boolean {
  return (
    (target instanceof HTMLInputElement && !NON_TEXT_INPUTS.has(target.type)) ||
    target instanceof HTMLTextAreaElement ||
    (target instanceof HTMLElement && target.isContentEditable)
  )
}

function isMobileFirefox(): boolean {
  const userAgent = navigator.userAgent
  return (/Firefox/.test(userAgent) && /Mobile/.test(userAgent)) || /FxiOS/.test(userAgent)
}

type Styles = Record<string, string>

/** Sets styles through the CSSOM, which a strict Content Security Policy allows. */
export function setStyles(element: Element | null | undefined, styles: Styles): void {
  if (!(element instanceof HTMLElement)) return
  for (const [name, value] of Object.entries(styles)) element.style.setProperty(name, value)
}

/** Sets styles, and returns a function that puts the element's whole style back. */
function assignStyles(element: HTMLElement, styles: Styles): () => void {
  const previous = element.style.cssText
  setStyles(element, styles)
  return () => {
    element.style.cssText = previous
  }
}

/** How far an element is translated along a direction's axis, from its computed transform. */
export function getTranslate(element: Element | null, direction: DrawerDirection): number | null {
  if (!element) return null
  const transform = getComputedStyle(element).transform
  let matrix = /^matrix3d\((.+)\)$/.exec(transform)
  if (matrix) return parseFloat(matrix[1]!.split(', ')[isVertical(direction) ? 13 : 12]!)
  matrix = /^matrix\((.+)\)$/.exec(transform)
  return matrix ? parseFloat(matrix[1]!.split(', ')[isVertical(direction) ? 5 : 4]!) : null
}

/** vaul's rubber band, for a drag past fully open. */
function dampen(value: number): number {
  return 8 * (Math.log(value + 1) - 2)
}

function translate(direction: DrawerDirection, value: number | string): string {
  const amount = isNumber(value) ? `${value}px` : value
  return isVertical(direction) ? `translate3d(0, ${amount}, 0)` : `translate3d(${amount}, 0, 0)`
}

/** `1` where closing moves it down or right (`bottom`, `right`), and `-1` where up or left. */
function closingSign(side: DrawerDirection): 1 | -1 {
  return side === 'bottom' || side === 'right' ? 1 : -1
}

/** The offset nearest to a position; the first of two as near. */
function nearest(offsets: readonly number[], position: number): number {
  return offsets.reduce((previous, current) =>
    Math.abs(current - position) < Math.abs(previous - position) ? current : previous,
  )
}

/** Whether `time` (if there is one) is less than `timeout` before `now`. */
function isWithin(time: number | null, timeout: number, now: number): boolean {
  return Boolean(time && now - time < timeout)
}

/** Whether nothing that starts on `element` drags the drawer. */
function refusesDrag(element: Element): boolean {
  return element.tagName === 'SELECT' || element.closest('[data-vaul-no-drag]') !== null
}

/**
 * Whether `element`, or one it is in, has scrolled, so a drag scrolls it back first. vaul climbs
 * to the document, past its portal; this drawer stays where it is rendered (in the top layer),
 * so the climb stops at the drawer, and a scrolled page or app container doesn't stop a drag.
 */
function hasScrolled(element: Element, drawer: HTMLElement | null): boolean {
  let current: Node | null = element
  while (current instanceof Element) {
    if (current.scrollHeight > current.clientHeight) {
      if (current.scrollTop !== 0) return true
      if (current.getAttribute('role') === 'dialog') return false
    }
    if (current === drawer) return false
    current = current.parentNode
  }
  return false
}

/** The height that keeps a drawer in the part of the window above the keyboard. */
function heightAbove(rect: DOMRect, viewportHeight: number, windowHeight: number): number {
  const top = rect.height > windowHeight * 0.8 ? rect.top : WINDOW_TOP_OFFSET
  const height = rect.height > viewportHeight ? viewportHeight - top : rect.height
  return Math.max(height, viewportHeight - rect.top)
}

/** How much of the drawer the window shows, along its axis. */
function visibleSize(drawer: HTMLElement, side: DrawerDirection): number {
  const window = drawer.ownerDocument.defaultView ?? globalThis.window
  const rect = drawer.getBoundingClientRect()
  return isVertical(side)
    ? Math.min(rect.height, window.innerHeight)
    : Math.min(rect.width, window.innerWidth)
}

/**
 * One drawer's state and parts: a Dialog's (`DialogController`), with vaul's gestures. The
 * content follows a drag along its axis and closes when let go far or fast enough, rests at its
 * snap points, fades the overlay as it goes, scales the page behind it, and moves a drawer it is
 * nested in back a step.
 */
export class DrawerController extends DialogController {
  readonly activeSnapPointState: ControllableState<SnapPoint | null>

  /** The window's size, kept as it resizes (snap points are measured against it). */
  @tracked private viewportSize: { width: number; height: number } | null = null

  /** Untracked on purpose, as vaul's ref: its enter animation is skipped when it starts open. */
  #shouldAnimate: boolean
  #openTime: number | null = null
  #dragStartTime: number | null = null
  #lastTimeDragPrevented: number | null = null
  #pointerStart = 0
  #keyboardIsOpen = false
  #previousDiffFromInitial = 0
  #drawerHeight = 0
  #drawerWidth = 0
  #initialDrawerHeight = 0
  // The content's own pointer tracking (vaul's Content).
  #contentPointerStart: { x: number; y: number } | null = null
  #lastKnownPointerEvent: PointerEvent | null = null
  #wasBeyondThePoint = false
  /** Whether the pending tap on the handle came from one with `preventCycle`. */
  #preventCycle = false
  /** Whether it closed itself (vaul's closeDrawer), so it goes back to its first snap point. */
  #resetOnClose = false
  /** The body whose background a scaled background put back, and the colour to restore. */
  #body: { element: HTMLElement; background: string } | null = null
  #previousScrollBehavior: string | null = null

  /** The Dialog's own `setOpen`, which this one wraps. */
  readonly #setDialogOpen = (this as DialogController).setOpen
  /** Its modes and timers: the open lifecycle, the drag, the handle's taps. */
  readonly #machine: DrawerMachine

  constructor(owner: { readonly args: DrawerArgs }) {
    super(owner)
    this.#shouldAnimate = !owner.args.defaultOpen
    this.activeSnapPointState = new ControllableState<SnapPoint | null>({
      value: () => this.args.activeSnapPoint,
      defaultValue: () => this.args.defaultActiveSnapPoint ?? this.args.snapPoints?.[0],
      onChange: () => this.args.onActiveSnapPointChange,
      fallback: null,
      name: 'activeSnapPoint',
    })
    this.#machine = drawerMachine(owner, {
      animationEnded: open => this.#animationEnded(open),
      cycleSnapPoints: isLongPress => this.#cycleSnapPoints(isLongPress),
      pinNested: () => this.#pinNested(),
      restoreBackground: () => this.#restoreBackground(),
    })
  }

  /** Whether it is being dragged now (or pressed, about to be). */
  get isDragging(): boolean {
    return this.#machine.isDragging
  }

  // ----- Arguments, with vaul's defaults ----------------------------------------------------

  override get args(): DrawerArgs {
    return super.args as DrawerArgs
  }

  override get slot(): string {
    return 'drawer'
  }

  get direction(): DrawerDirection {
    return this.args.direction ?? 'bottom'
  }

  /**
   * The physical edge it is on: its direction, but with left and right swapped right to left
   * (where `left`, the inline start, is on the right).
   */
  get side(): DrawerDirection {
    const direction = this.direction
    if (isVertical(direction)) return direction
    const element = this.contentElement ?? this.triggerElement
    if (!isRTL(element)) return direction
    return direction === 'left' ? 'right' : 'left'
  }

  get dismissible(): boolean {
    return this.args.dismissible ?? true
  }

  get snapPoints(): readonly SnapPoint[] | undefined {
    return this.args.snapPoints
  }

  get hasSnapPoints(): boolean {
    return (this.snapPoints?.length ?? 0) > 0
  }

  get fadeFromIndex(): number | undefined {
    const snapPoints = this.snapPoints
    return this.args.fadeFromIndex ?? (snapPoints ? snapPoints.length - 1 : undefined)
  }

  get closeThreshold(): number {
    return this.args.closeThreshold ?? CLOSE_THRESHOLD
  }

  get scrollLockTimeout(): number {
    return this.args.scrollLockTimeout ?? SCROLL_LOCK_TIMEOUT
  }

  get repositionInputs(): boolean {
    return this.args.repositionInputs ?? true
  }

  // ----- Snap points (vaul's useSnapPoints) -------------------------------------------------

  get activeSnapPoint(): SnapPoint | null {
    return this.activeSnapPointState.value
  }

  setActiveSnapPoint = (snapPoint: SnapPoint | null): void => {
    this.activeSnapPointState.set(snapPoint)
  }

  get activeSnapPointIndex(): number | null {
    return this.snapPoints?.findIndex(point => point === this.activeSnapPoint) ?? null
  }

  get isLastSnapPoint(): boolean {
    const snapPoints = this.snapPoints
    return Boolean(snapPoints && this.activeSnapPoint === snapPoints[snapPoints.length - 1])
  }

  /** Whether the overlay shows: always without snap points, else from `fadeFromIndex` on. */
  get shouldFade(): boolean {
    const snapPoints = this.snapPoints
    if (!snapPoints) return true
    const index = this.fadeFromIndex
    return (
      snapPoints.length > 0 &&
      index !== undefined &&
      !Number.isNaN(index) &&
      snapPoints[index] === this.activeSnapPoint
    )
  }

  get #viewport(): { width: number; height: number } {
    const window = this.contentElement?.ownerDocument.defaultView ?? globalThis.window
    return this.viewportSize ?? { width: window.innerWidth, height: window.innerHeight }
  }

  /** Called when the window resizes, so the snap points are measured again. */
  measure = (): void => {
    const window = this.contentElement?.ownerDocument.defaultView ?? globalThis.window
    this.viewportSize = { width: window.innerWidth, height: window.innerHeight }
  }

  /** Each snap point as the translation, in pixels along its axis, that rests the drawer there. */
  get snapPointsOffset(): number[] {
    const side = this.side
    const { width, height } = this.#viewport
    return (this.snapPoints ?? []).map(snapPoint => {
      const isPx = isString(snapPoint)
      const value = isPx ? parseInt(snapPoint, 10) : 0
      if (isVertical(side)) {
        const size = isPx ? value : snapPoint * height
        return side === 'bottom' ? height - size : -height + size
      }
      const size = isPx ? value : snapPoint * width
      return side === 'right' ? width - size : -width + size
    })
  }

  get activeSnapPointOffset(): number | null {
    const index = this.activeSnapPointIndex
    return index !== null ? (this.snapPointsOffset[index] ?? null) : null
  }

  /** Rests the drawer at the snap point with this offset, and makes it the active one. */
  snapToPoint(dimension: number | undefined): void {
    const offsets = this.snapPointsOffset
    const index = dimension === undefined ? -1 : offsets.indexOf(dimension)
    this.applySnapPoint(index)
    this.setActiveSnapPoint(this.snapPoints?.[Math.max(index, 0)] ?? null)
  }

  /** Moves the drawer to a snap point and fades the overlay to match, as vaul's snapToPoint. */
  applySnapPoint(index: number): void {
    const offsets = this.snapPointsOffset
    const dimension = offsets[index]
    // At the last snap point it may scroll, so it can't be dragged for a moment (vaul's
    // onSnapPointChange).
    if (this.snapPoints && index === offsets.length - 1) this.#openTime = Date.now()
    if (dimension === undefined) return
    setStyles(this.contentElement, {
      transition: transformTransition,
      transform: translate(this.side, dimension),
    })
    const fadeFrom = this.fadeFromIndex
    const transparent =
      index !== offsets.length - 1 &&
      fadeFrom !== undefined &&
      index !== fadeFrom &&
      index < fadeFrom
    setStyles(this.overlayElement, {
      transition: opacityTransition,
      opacity: transparent ? '0' : '1',
    })
  }

  /** Lets go of a drag at a snap point, or closes it: `draggedDistance` is toward open. */
  #releaseSnapPoints(draggedDistance: number, velocity: number): void {
    const fadeFrom = this.fadeFromIndex
    const offsets = this.snapPointsOffset
    if (fadeFrom === undefined || offsets.length === 0) return
    const position = (this.activeSnapPointOffset ?? 0) - draggedDistance * closingSign(this.side)
    if (this.activeSnapPointIndex === fadeFrom - 1) {
      setStyles(this.overlayElement, { transition: opacityTransition })
    }

    const isOpening = draggedDistance > 0
    if (!this.args.snapToSequentialPoint && velocity > 2) {
      this.#fling(isOpening, offsets)
    } else if (
      velocity > VELOCITY_THRESHOLD &&
      Math.abs(draggedDistance) < this.#windowSize * 0.4
    ) {
      this.#swipe(isOpening, offsets)
    } else {
      this.snapToPoint(nearest(offsets, position))
    }
  }

  /** A very fast drag: all the way open, or closed. */
  #fling(isOpening: boolean, offsets: readonly number[]): void {
    if (isOpening) this.snapToPoint(offsets.at(-1))
    else if (this.dismissible) this.closeDrawer()
    else this.snapToPoint(offsets[0])
  }

  /** A fast, short drag: one snap point on, or closed from the first. */
  #swipe(isOpening: boolean, offsets: readonly number[]): void {
    const index = this.activeSnapPointIndex
    // Swiped open at the last snap point: stay there.
    if (isOpening && this.isLastSnapPoint) {
      this.snapToPoint(offsets.at(-1))
      return
    }
    if (index === 0 && !isOpening && this.dismissible) this.closeDrawer()
    if (index === null) return
    this.snapToPoint(offsets[index + (isOpening ? 1 : -1)])
  }

  #dragSnapPoints(draggedDistance: number): void {
    const activeOffset = this.activeSnapPointOffset
    if (activeOffset === null) return
    const side = this.side
    const sign = closingSign(side)
    const value = activeOffset - draggedDistance * sign
    // Not past the last (largest) snap point.
    if (value * sign < this.snapPointsOffset.at(-1)! * sign) return
    setStyles(this.contentElement, { transform: translate(side, value) })
  }

  /** The window's size along the drawer's axis. */
  get #windowSize(): number {
    const { width, height } = this.#viewport
    return isVertical(this.side) ? height : width
  }

  /** How far the snap point at `index` is from the one below it, or from closed for the first. */
  #distanceBelow(index: number): number {
    const offsets = this.snapPointsOffset
    // vaul has no offset below the first snap point, and gives NaN.
    const below = offsets[index - 1] ?? this.#windowSize * closingSign(this.side)
    return Math.abs(offsets[index]! - below)
  }

  #snapPointsPercentageDragged(absDraggedDistance: number, isOpening: boolean): number | null {
    const activeIndex = this.activeSnapPointIndex
    const fadeFrom = this.fadeFromIndex
    if (activeIndex === null || fadeFrom === undefined) return null
    // Dragging to a snap point that is supposed to have an overlay.
    if (activeIndex === fadeFrom - 1) {
      // Don't animate, but still use this one when dragging away from the overlay snap point.
      return isOpening ? 1 - absDraggedDistance / this.#distanceBelow(fadeFrom) : 1
    }
    if (activeIndex >= fadeFrom && isOpening) return 0
    return this.shouldFade ? absDraggedDistance / this.#distanceBelow(activeIndex) : null
  }

  // ----- Opening and closing -------------------------------------------------------------------

  /** Opens or closes it, whatever `@dismissible` says (your own code calling it decides). */
  override setOpen = (open: boolean): void => {
    const was = this.isOpen
    if (was && !open) this.cancelDrag()
    this.#setDialogOpen(open)
    // Only once the close is committed: a controlled `@open` may refuse it.
    if (was && !this.isOpen) this.#resetOnClose = true
  }

  /** A close part, a `<form method="dialog">`: closes it, if it is dismissible. */
  override hide = (): void => {
    if (this.dismissible) this.setOpen(false)
  }

  /** The trigger: opens it, or closes it if it is dismissible. */
  override toggle = (): void => {
    if (this.isOpen) this.hide()
    else this.setOpen(true)
  }

  /** Escape or a press outside: closes it, if it is dismissible. */
  override dismiss = (): void => this.hide()

  /** Closes it after a drag (vaul's closeDrawer). */
  closeDrawer(): void {
    this.setOpen(false)
  }

  /**
   * Called by the root when it has opened or closed, however that came about: `initial` when it
   * renders open, where nothing slides in (and, as vaul's, `onAnimationEnd` isn't called).
   */
  openChanged(open: boolean, initial = false): void {
    const root = (this.contentElement ?? this.triggerElement)?.ownerDocument.documentElement
    if (open) {
      this.#openTime = Date.now()
      this.#resetOnClose = false
    }
    if (root) this.#setScrollBehavior(root, open)
    this.args.parent?.onNestedOpenChange(open)
    if (!open) this.#machine.closed()
    else if (initial) this.#machine.startedOpen()
    else this.#machine.opened()
  }

  /** The page scrolls at once while it is open, as vaul makes it, and as before once closed. */
  #setScrollBehavior(root: HTMLElement, open: boolean): void {
    if (open) {
      this.#previousScrollBehavior = root.style.scrollBehavior
      root.style.scrollBehavior = 'auto'
    } else if (this.#previousScrollBehavior !== null) {
      root.style.scrollBehavior = this.#previousScrollBehavior
      this.#previousScrollBehavior = null
    }
  }

  /** It finished opening or closing; if it closed itself, it goes back to its first snap point. */
  #animationEnded(open: boolean): void {
    const snapPoints = this.snapPoints
    if (!open && this.#resetOnClose && snapPoints) this.setActiveSnapPoint(snapPoints[0] ?? null)
    this.#resetOnClose = false
    this.args.onAnimationEnd?.(open)
  }

  /** Called by the root once it has rendered, a frame after which opening animates. */
  rendered(): void {
    requestAnimationFrame(() => (this.#shouldAnimate = true))
  }

  teardown(): void {
    this.#machine.stop()
    // The wait for the body's background died with the machine.
    this.#restoreBackground()
  }

  // ----- Focus and presses outside, as vaul's Content passes them to Radix's ------------------

  /** Focus goes to the drawer itself, unless `@autoFocus` asks for its first focusable element. */
  override onOpenAutoFocus(event: Event, handler?: (event: Event) => void): void {
    handler?.(event)
    if (event.defaultPrevented || this.args.autoFocus) return
    event.preventDefault()
    this.contentElement?.focus({ preventScroll: true })
  }

  override onPointerDownOutside(
    event: PointerDownOutsideEvent,
    handler?: (event: PointerDownOutsideEvent) => void,
  ): void {
    handler?.(event)
    // A press outside a non-modal drawer leaves it open.
    if (!this.isModal || event.defaultPrevented) {
      event.preventDefault()
      return
    }
    this.#keyboardIsOpen = false
    super.onPointerDownOutside(event)
  }

  /** Focus moving outside never closes a drawer. */
  override onFocusOutside(
    event: FocusOutsideEvent,
    handler?: (event: FocusOutsideEvent) => void,
  ): void {
    handler?.(event)
    event.preventDefault()
  }

  // ----- Dragging (vaul's Root) ------------------------------------------------------------

  /** A pointer went down on the drawer: it may be the start of a drag. */
  onPress(event: PointerEvent): void {
    const drawer = this.contentElement
    if (!this.dismissible && !this.snapPoints) return
    if (drawer && !(event.target instanceof Node && drawer.contains(event.target))) return
    const rect = drawer?.getBoundingClientRect()
    this.#drawerHeight = rect?.height ?? 0
    this.#drawerWidth = rect?.width ?? 0
    this.#machine.press()
    this.#dragStartTime = Date.now()
    // Keep the pointer while it leaves the drawer. A pointer that isn't active (an event a test
    // dispatches) can't be captured.
    try {
      if (event.target instanceof Element) event.target.setPointerCapture(event.pointerId)
    } catch {
      // Nothing to capture.
    }
    this.#pointerStart = this.#along(event)
  }

  /** Where a pointer is along the drawer's axis. */
  #along(event: MouseEvent): number {
    return isVertical(this.side) ? event.pageY : event.pageX
  }

  /** Whether a drag that started on `element` moves the drawer, rather than scrolling. */
  #shouldDrag(element: Element, isOpening: boolean): boolean {
    if (refusesDrag(element)) return false
    const side = this.side
    if (!isVertical(side)) return true
    const now = Date.now()
    // Still opening: let it scroll.
    if (isWithin(this.#openTime, 500, now)) return false
    const drawer = this.contentElement
    const swipeAmount = getTranslate(drawer, side)
    if (swipeAmount !== null && swipeAmount * closingSign(side) > 0) return true
    // Text is selected.
    if (element.ownerDocument.getSelection()?.toString()) return false
    const scrolledLately =
      swipeAmount === 0 && isWithin(this.#lastTimeDragPrevented, this.scrollLockTimeout, now)
    // Dragging it open: scroll instead.
    if (scrolledLately || isOpening || hasScrolled(element, drawer)) {
      this.#lastTimeDragPrevented = now
      return false
    }
    return true
  }

  #mayDrag(event: PointerEvent, isOpening: boolean): boolean {
    return this.#machine.isMoving || this.#shouldDrag(event.target as Element, isOpening)
  }

  /** The pointer moved while pressed: the drawer follows it. */
  onDrag(event: PointerEvent): void {
    const drawer = this.contentElement
    if (!drawer || !this.isDragging) return
    const side = this.side
    const sign = closingSign(side)
    const draggedDistance = (this.#pointerStart - this.#along(event)) * sign
    const isOpening = draggedDistance > 0
    const percentageDragged = this.#percentageDragged(Math.abs(draggedDistance), isOpening)
    if (!isOpening && this.#isHeldOpen(percentageDragged)) return
    if (!this.#mayDrag(event, isOpening)) return

    const snapPoints = this.snapPoints
    const wrapper = drawer.ownerDocument.querySelector(WRAPPER)
    this.#startDragging(drawer)
    if (snapPoints) {
      this.#dragSnapPoints(draggedDistance)
    } else if (isOpening) {
      // Past fully open, without snap points: a rubber band.
      const value = Math.min(dampen(draggedDistance) * -1, 0) * sign
      setStyles(drawer, { transform: translate(side, value) })
      return
    }

    this.#fadeOverlay(event, percentageDragged)
    this.#scaleWrapper(wrapper, percentageDragged)
    if (!snapPoints) {
      setStyles(drawer, { transform: translate(side, Math.abs(draggedDistance) * sign) })
    }
  }

  /** Once it drags, it keeps dragging until let go, with no transition. */
  #startDragging(drawer: HTMLElement): void {
    drawer.classList.add(DRAG_CLASS)
    this.#machine.move()
    setStyles(drawer, { transition: 'none' })
    setStyles(this.overlayElement, { transition: 'none' })
  }

  /** How far toward closed a drag has gone, where 1 is closed. */
  #percentageDragged(absDraggedDistance: number, isOpening: boolean): number {
    const size = isVertical(this.side) ? this.#drawerHeight : this.#drawerWidth
    return (
      this.#snapPointsPercentageDragged(absDraggedDistance, isOpening) ?? absDraggedDistance / size
    )
  }

  /** A drawer that can't be dismissed can't be dragged closed past its first snap point. */
  #isHeldOpen(percentageDragged: number): boolean {
    if (!this.snapPoints || this.dismissible) return false
    return this.activeSnapPointIndex === 0 || percentageDragged >= 1
  }

  /** Fades the overlay as the drawer is dragged, and tells the callback and its parent. */
  #fadeOverlay(event: PointerEvent, percentageDragged: number): void {
    const fadeFrom = this.fadeFromIndex
    if (!this.shouldFade && !(fadeFrom && this.activeSnapPointIndex === fadeFrom - 1)) return
    this.args.onDrag?.(event, percentageDragged)
    this.args.parent?.onNestedDrag(percentageDragged)
    setStyles(this.overlayElement, { opacity: `${1 - percentageDragged}`, transition: 'none' })
  }

  /** Brings the page behind forward as the drawer is dragged. */
  #scaleWrapper(wrapper: Element | null, percentageDragged: number): void {
    if (!wrapper || !this.overlayElement || !this.args.shouldScaleBackground) return
    const scale = Math.min(this.#scale() + percentageDragged * (1 - this.#scale()), 1)
    const offset = Math.max(0, 14 - percentageDragged * 14)
    setStyles(wrapper, {
      'border-radius': `${8 - percentageDragged * 8}px`,
      transform: `scale(${scale}) ${translate(this.side, offset)}`,
      transition: 'none',
    })
  }

  /** The scale of the page behind, while the drawer is open over it. */
  #scale(): number {
    const width = this.#viewport.width
    return (width - WINDOW_TOP_OFFSET) / width
  }

  /** Stops a drag without letting it go anywhere. */
  cancelDrag(): void {
    const drawer = this.contentElement
    if (!this.isDragging || !drawer) return
    drawer.classList.remove(DRAG_CLASS)
    this.#machine.release()
  }

  /** Puts it back where it rests, after a drag that didn't close it. */
  resetDrawer(): void {
    const drawer = this.contentElement
    if (!drawer) return
    const side = this.side
    const swipeAmount = getTranslate(drawer, side)
    setStyles(drawer, { transform: 'translate3d(0, 0, 0)', transition: transformTransition })
    setStyles(this.overlayElement, { transition: opacityTransition, opacity: '1' })
    // Swiped open: the background stays as it is.
    if (swipeAmount && swipeAmount > 0) this.#resetWrapper(drawer)
  }

  /** Scales the page behind as it was before the drag, while the drawer is open. */
  #resetWrapper(drawer: HTMLElement): void {
    if (!this.args.shouldScaleBackground || !this.isOpen) return
    const side = this.side
    setStyles(drawer.ownerDocument.querySelector(WRAPPER), {
      'border-radius': `${BORDER_RADIUS}px`,
      overflow: 'hidden',
      transform: `scale(${this.#scale()}) ${translate(side, BACKGROUND_OFFSET)}`,
      'transform-origin': isVertical(side) ? 'top' : 'left',
      'transition-property': 'transform, border-radius',
      'transition-duration': `${DURATION}s`,
      'transition-timing-function': EASE,
    })
  }

  /** The pointer let go: close it, snap it, or put it back. */
  onRelease(event: PointerEvent | MouseEvent | null): void {
    const drawer = this.contentElement
    if (!this.isDragging || !drawer) return
    drawer.classList.remove(DRAG_CLASS)
    this.#machine.release()
    const dragEndTime = Date.now()
    const side = this.side
    const swipeAmount = getTranslate(drawer, side)
    const isDrag = event?.target instanceof Element && this.#shouldDrag(event.target, false)
    if (!event || !isDrag || !swipeAmount || this.#dragStartTime === null) return

    const timeTaken = dragEndTime - this.#dragStartTime
    const draggedDistance = (this.#pointerStart - this.#along(event)) * closingSign(side)
    const velocity = Math.abs(draggedDistance) / Math.max(timeTaken, 1)
    const pointerEvent = event as PointerEvent

    if (this.snapPoints) {
      this.#releaseSnapPoints(draggedDistance, velocity)
      this.#resetWrapper(drawer)
      // A fast drag may have closed it (vaul says that it stays open all the same).
      this.#released(pointerEvent, this.isOpen)
    } else if (draggedDistance > 0) {
      // Moved toward open: nothing to do but put it back.
      this.resetDrawer()
      this.#released(pointerEvent, true)
    } else {
      this.#releaseTowardClosed(pointerEvent, drawer, velocity, Math.abs(swipeAmount))
    }
  }

  /** Closes it when it went far or fast enough, or puts it back. */
  #releaseTowardClosed(
    event: PointerEvent,
    drawer: HTMLElement,
    velocity: number,
    distance: number,
  ): void {
    const threshold = () => visibleSize(drawer, this.side) * this.closeThreshold
    if (velocity > VELOCITY_THRESHOLD || distance >= threshold()) {
      this.closeDrawer()
      this.#released(event, false)
    } else {
      this.#released(event, true)
      this.resetDrawer()
    }
  }

  #released(event: PointerEvent, open: boolean): void {
    this.args.onRelease?.(event, open)
    this.args.parent?.onNestedRelease(open)
  }

  // ----- A drawer nested in this one (vaul's NestedRoot) -----------------------------------

  /** A drawer nested in this one opened or closed: step this one back, or forward again. */
  onNestedOpenChange(open: boolean): void {
    const drawer = this.contentElement
    const width = this.#viewport.width
    const scale = open ? (width - NESTED_DISPLACEMENT) / width : 1
    const initialTranslate = open ? -NESTED_DISPLACEMENT : 0
    setStyles(drawer, {
      transition: transformTransition,
      transform: `scale(${scale}) ${translate(this.side, initialTranslate)}`,
    })
    if (!open && drawer) this.#machine.nestedClosed()
    else this.#machine.nestedOpened()
  }

  /** Half a second after a nested drawer closed: pin this one where it came forward to. */
  #pinNested(): void {
    const drawer = this.contentElement
    if (!drawer) return
    const side = this.side
    const value = getTranslate(drawer, side) ?? 0
    setStyles(drawer, { transition: 'none', transform: translate(side, value) })
  }

  /** A drawer nested in this one is dragged: this one comes forward as it goes. */
  onNestedDrag(percentageDragged: number): void {
    if (percentageDragged < 0) return
    const width = this.#viewport.width
    const initialScale = (width - NESTED_DISPLACEMENT) / width
    const scale = initialScale + percentageDragged * (1 - initialScale)
    const offset = -NESTED_DISPLACEMENT + percentageDragged * NESTED_DISPLACEMENT
    setStyles(this.contentElement, {
      transform: `scale(${scale}) ${translate(this.side, offset)}`,
      transition: 'none',
    })
  }

  /** A drawer nested in this one was let go: if it stays open, this one steps back again. */
  onNestedRelease(open: boolean): void {
    if (!open) return
    const side = this.side
    const { width, height } = this.#viewport
    const dimension = isVertical(side) ? height : width
    const scale = (dimension - NESTED_DISPLACEMENT) / dimension
    setStyles(this.contentElement, {
      transition: transformTransition,
      transform: `scale(${scale}) ${translate(side, -NESTED_DISPLACEMENT)}`,
    })
  }

  // ----- The scaled background (vaul's useScaleBackground) ----------------------------------

  /** Scales the background back, while it is open; returns the function that undoes it. */
  scaleBackground(element: HTMLElement): (() => void) | undefined {
    const document = element.ownerDocument
    const wrapper = document.querySelector(WRAPPER)
    if (!(wrapper instanceof HTMLElement)) return undefined
    this.#afterRender(() => this.#machine.backgroundScaled())
    const body = document.body
    const initialBackground = body.style.backgroundColor
    const vertical = isVertical(this.side)
    if (this.args.setBackgroundColorOnScale !== false && !this.args.noBodyStyles) {
      assignStyles(body, { background: 'black' })
    }
    assignStyles(wrapper, {
      'transform-origin': vertical ? 'top' : 'left',
      'transition-property': 'transform, border-radius',
      'transition-duration': `${DURATION}s`,
      'transition-timing-function': EASE,
    })
    const restoreWrapper = assignStyles(wrapper, {
      'border-radius': `${BORDER_RADIUS}px`,
      overflow: 'hidden',
      transform: `scale(${this.#scale()}) ${translate(this.side, BACKGROUND_OFFSET)}`,
    })
    return () => {
      restoreWrapper()
      this.#body = { element: body, background: initialBackground }
      // Torn down with the drawer, there is no machine left to wait: restore it now.
      if (this.#machine.status === 'active')
        this.#afterRender(() => this.#machine.backgroundReleased())
      else this.#restoreBackground()
    }
  }

  /**
   * Sends to the machine once the render is over: the modifier that scales the background runs
   * in a render that has read the machine, and a render can't change state it has read.
   */
  #afterRender(send: () => void): void {
    void waitForPromise(
      Promise.resolve().then(() => {
        if (this.#machine.status === 'active') send()
        else this.#restoreBackground()
      }),
    )
  }

  #restoreBackground(): void {
    const body = this.#body
    this.#body = null
    if (!body) return
    if (body.background) body.element.style.background = body.background
    else body.element.style.removeProperty('background')
  }

  // ----- A phone's keyboard (vaul's repositionInputs) ----------------------------------------

  /** The visual viewport resized: if a phone's keyboard opened over an input, keep it in view. */
  onVisualViewportChange = (): void => {
    const drawer = this.contentElement
    if (!drawer || !this.repositionInputs) return
    const window = drawer.ownerDocument.defaultView ?? globalThis.window
    if (!isInput(drawer.ownerDocument.activeElement) && !this.#keyboardIsOpen) return
    this.#resizeBesideKeyboard(drawer, window.visualViewport?.height || 0, window.innerHeight)
  }

  #resizeBesideKeyboard(drawer: HTMLElement, viewportHeight: number, windowHeight: number): void {
    const rect = drawer.getBoundingClientRect()
    if (!this.#initialDrawerHeight) this.#initialDrawerHeight = rect.height
    // How much of the window the keyboard hides.
    const hidden = this.#hiddenHeight(windowHeight - viewportHeight)
    if (rect.height > viewportHeight || this.#keyboardIsOpen) {
      const height = this.args.fixed
        ? rect.height - hidden
        : heightAbove(rect, viewportHeight, windowHeight)
      drawer.style.height = `${height}px`
    } else if (!isMobileFirefox()) {
      drawer.style.height = `${this.#initialDrawerHeight}px`
    }
    const isAtSnapPoint = this.hasSnapPoints && !this.#keyboardIsOpen
    drawer.style.bottom = isAtSnapPoint ? '0px' : `${hidden}px`
  }

  /**
   * How much of the drawer is out of view: what the keyboard hides, and what its snap point
   * does. It also keeps whether the keyboard is open.
   */
  #hiddenHeight(keyboard: number): number {
    // A change of 60px or more means the keyboard really opened or closed.
    if (Math.abs(this.#previousDiffFromInitial - keyboard) > 60) {
      this.#keyboardIsOpen = !this.#keyboardIsOpen
    }
    const index = this.activeSnapPointIndex
    const atSnapPoint = this.hasSnapPoints && index ? this.snapPointsOffset[index] || 0 : 0
    this.#previousDiffFromInitial = keyboard + atSnapPoint
    return Math.max(this.#previousDiffFromInitial, 0)
  }

  // ----- The content's pointer (vaul's Content) ----------------------------------------------

  /** Whether a pointer that has moved by `delta` is dragging along the drawer's axis. */
  #isDeltaInDirection(delta: { x: number; y: number }, threshold: number): boolean {
    if (this.#wasBeyondThePoint) return true
    const side = this.side
    const vertical = isVertical(side)
    const along = vertical ? delta.y : delta.x
    if (along * closingSign(side) >= 0 && Math.abs(along) <= threshold) {
      const isDeltaX = Math.abs(delta.x) > Math.abs(delta.y)
      return isDeltaX !== vertical
    }
    this.#wasBeyondThePoint = true
    return true
  }

  #contentPointerDown = (event: PointerEvent): void => {
    if (this.args.handleOnly) return
    this.#contentPointerStart = { x: event.pageX, y: event.pageY }
    this.onPress(event)
  }

  #contentPointerMove = (event: PointerEvent): void => {
    this.#lastKnownPointerEvent = event
    if (this.args.handleOnly || !this.#contentPointerStart) return
    const y = event.pageY - this.#contentPointerStart.y
    const x = event.pageX - this.#contentPointerStart.x
    const threshold = event.pointerType === 'touch' ? 10 : 2
    if (this.#isDeltaInDirection({ x, y }, threshold)) this.onDrag(event)
    else if (Math.abs(x) > threshold || Math.abs(y) > threshold) this.#contentPointerStart = null
  }

  #contentPointerUp = (event: PointerEvent | null): void => {
    this.#contentPointerStart = null
    this.#wasBeyondThePoint = false
    this.onRelease(event)
  }

  #contentPointerOut = (): void => this.#contentPointerUp(this.#lastKnownPointerEvent)

  #contentContextMenu = (): void => {
    if (this.#lastKnownPointerEvent) this.#contentPointerUp(this.#lastKnownPointerEvent)
  }

  // ----- The parts' attributes and listeners, beside a Dialog's ------------------------------

  /** vaul's attributes and pointer listeners on the content, beside the Dialog's content part. */
  drawerContent: PartModifier = part<HTMLElement>(() => ({
    attributes: {
      'data-vaul-drawer': '',
      'data-vaul-drawer-direction': this.direction,
      'data-vaul-snap-points': this.isOpen && this.hasSnapPoints ? 'true' : 'false',
      'data-vaul-custom-container': 'false',
      'data-vaul-animate': this.#shouldAnimate ? 'true' : 'false',
      'data-snap-point': this.hasSnapPoints ? String(this.activeSnapPoint) : undefined,
    },
    // The Dialog's content part keeps the element too, but it is installed after this one, and
    // the drawer's own modifiers need it from the start.
    element: element => {
      this.contentElement = element
      return () => {
        if (this.contentElement === element) this.contentElement = null
      }
    },
    on: {
      pointerdown: this.#contentPointerDown,
      pointermove: this.#contentPointerMove,
      pointerup: this.#contentPointerUp,
      pointerout: this.#contentPointerOut,
      contextmenu: this.#contentContextMenu,
    },
  }))

  /** vaul's attributes on the overlay, beside the Dialog's overlay part. */
  drawerOverlay: PartModifier = part<HTMLElement>(() => ({
    attributes: {
      'data-vaul-overlay': '',
      'data-vaul-snap-points': this.isOpen && this.hasSnapPoints ? 'true' : 'false',
      'data-vaul-snap-points-overlay': this.isOpen && this.shouldFade ? 'true' : 'false',
      'data-vaul-animate': this.#shouldAnimate ? 'true' : 'false',
    },
    on: { mouseup: (event: MouseEvent) => this.onRelease(event) },
  }))

  // ----- The handle (vaul's Handle) ----------------------------------------------------------

  #cancelHandleInteraction = (): void => this.#machine.handleCancel()

  /** A tap on the handle: the next snap point, or closed after the last. */
  #cycleSnapPoints(isLongPress: boolean): void {
    // A tap while dragging, or a long press, isn't a tap.
    const isTap = !this.isDragging && !this.#preventCycle && !isLongPress
    this.#cancelHandleInteraction()
    if (!isTap) return
    const snapPoints = this.snapPoints
    // Without snap points there is nothing to cycle. (vaul 1.1.2 closes a drawer that isn't
    // dismissible here, which its own `dismissible` contradicts; Joinery doesn't.)
    if (!snapPoints?.length) return
    if (this.isLastSnapPoint && this.dismissible) {
      this.closeDrawer()
      return
    }
    const index = snapPoints.findIndex(point => point === this.activeSnapPoint)
    if (index === -1) return
    this.setActiveSnapPoint(snapPoints[index + 1] ?? null)
  }

  /** Makes your own element the handle: `<div {{d.handle}}>`. */
  handle: PartModifier<HTMLElement, { preventCycle?: boolean }> = part<
    HTMLElement,
    { preventCycle?: boolean }
  >(named => ({
    attributes: {
      'data-vaul-drawer-visible': this.isOpen ? 'true' : 'false',
      'data-vaul-handle': '',
      'aria-hidden': 'true',
      'data-slot': `${this.slot}-handle`,
      'data-test-jn-part': 'handle',
    },
    on: {
      click: () => {
        // A click that ends a long press isn't a tap (vaul's shouldCancelInteraction).
        if (this.#machine.isLongPress) {
          this.#cancelHandleInteraction()
          return
        }
        this.#preventCycle = Boolean(named.preventCycle)
        this.#machine.tap()
      },
      pointercancel: this.#cancelHandleInteraction,
      pointerdown: (event: PointerEvent) => {
        if (this.args.handleOnly) this.onPress(event)
        // Held long, it isn't a tap.
        this.#machine.handleDown()
      },
      pointermove: (event: PointerEvent) => {
        if (this.args.handleOnly) this.onDrag(event)
      },
    },
  }))
}
