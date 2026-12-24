// Importing @switchyard-ts/ember wires tracking and test waiters, as the drawer's machine does.
import { machine } from '@switchyard-ts/ember'
import { Machine, State, transition } from '@switchyard-ts/core'

/** Where a gesture is. */
export class GestureState extends State {
  declare private readonly brand: never
  /** No pointer is down. */
  static Idle = GestureState.of('idle')
  /** One pointer is down and has not moved past the threshold: maybe a click. */
  static Pressed = GestureState.of('pressed')
  /** One pointer moves the camera. */
  static Dragging = GestureState.of('dragging')
  /** Two pointers zoom and move the camera. */
  static Pinching = GestureState.of('pinching')
}

/** How a drag moved, for the host to read as a pan or an orbit. */
export interface DragInput {
  /**
   * Whether the user asked to pan, not to orbit: the middle or right button, Shift, or a
   * two-finger move. A 2D view pans either way.
   */
  pan: boolean
  /** `mouse`, `pen` or `touch`. */
  pointerType: string
}

/** What a gesture changes. The host turns each call into a new camera state. */
export interface GestureHost {
  /** A drag moved by (`dx`, `dy`) CSS pixels. */
  drag(dx: number, dy: number, input: DragInput): void
  /** A wheel or a pinch zoomed by `factor` around a point of the page (client coordinates). */
  zoom(factor: number, clientX: number, clientY: number): void
  /** The gesture is over: every pointer is up. */
  end?(): void
}

interface Point {
  x: number
  y: number
}

/** How far, in CSS pixels, one pointer moves before a press becomes a drag. */
export const DRAG_THRESHOLD = 3

/** How much one wheel pixel zooms: 100px of wheel is about 22%. */
const WHEEL_ZOOM = 0.002

/** A wheel's delta in pixels, whatever unit the browser gives. */
function wheelPixels(event: WheelEvent): number {
  if (event.deltaMode === 1) return event.deltaY * 16
  if (event.deltaMode === 2) return event.deltaY * 400
  return event.deltaY
}

function midpoint(a: Point, b: Point): Point {
  return { x: (a.x + b.x) / 2, y: (a.y + b.y) / 2 }
}

function span(a: Point, b: Point): number {
  return Math.hypot(a.x - b.x, a.y - b.y)
}

/**
 * One view's pointer gestures, as a chart: a press, a drag, and a two-pointer pinch. The
 * `gesture` modifier feeds it the element's pointer and wheel events; it calls its host with
 * each drag and zoom, so one machine serves a 2D pan and zoom view and a 3D camera.
 *
 * Its own fields hold the pointers, so the guards can read them (a guard sees only the machine).
 */
export class GestureMachine extends Machine<GestureState> {
  readonly host: GestureHost

  /** The pointers that are down, by `pointerId`, in client coordinates. */
  readonly pointers = new Map<number, Point>()

  /** Where the one pointer was at the last step. */
  #last: Point = { x: 0, y: 0 }

  /** Where it went down. */
  #start: Point = { x: 0, y: 0 }

  /** The two pointers' midpoint and span at the last step of a pinch. */
  #pinch = { center: { x: 0, y: 0 }, span: 1 }

  /** Whether the drag pans: set when the first pointer goes down. */
  #pan = false

  #pointerType = 'mouse'

  constructor(host: GestureHost) {
    super()
    this.host = host
  }

  /** Whether one pointer has moved past the threshold since it went down. */
  get isPastThreshold(): boolean {
    return span(this.#last, this.#start) > DRAG_THRESHOLD
  }

  /** Whether a gesture is going on: a pointer is down. */
  get isActive(): boolean {
    return this.state !== GestureState.Idle
  }

  // ----- Events from the modifier ------------------------------------------------------

  /** A pointer went down on the view. A third pointer is left out. */
  pointerDown(event: PointerEvent): void {
    if (this.pointers.size >= 2 || this.pointers.has(event.pointerId)) return
    const point = { x: event.clientX, y: event.clientY }
    this.pointers.set(event.pointerId, point)
    if (this.pointers.size === 1) {
      this.#pan = event.button === 1 || event.button === 2 || event.shiftKey
      this.#pointerType = event.pointerType || 'mouse'
      this.#start = point
      this.#last = point
      this.press()
    } else {
      this.pinch()
    }
  }

  /** A pointer moved. Pointers that are not down are left out. */
  pointerMove(event: PointerEvent): void {
    if (!this.pointers.has(event.pointerId)) return
    this.pointers.set(event.pointerId, { x: event.clientX, y: event.clientY })
    if (this.pointers.size === 1) this.#last = { x: event.clientX, y: event.clientY }
    // A press that has not moved past the threshold stays a press: no event, no warning.
    if (this.state === GestureState.Pressed && !this.isPastThreshold) return
    this.move()
  }

  /** A pointer went up, or the browser cancelled it. */
  pointerUp(event: PointerEvent): void {
    if (!this.pointers.delete(event.pointerId)) return
    if (this.pointers.size === 0) this.release()
    else this.unpinch()
  }

  /** The wheel turned over the view: it zooms around the pointer. */
  wheel(event: WheelEvent): void {
    const factor = Math.exp(-wheelPixels(event) * WHEEL_ZOOM)
    if (factor !== 1) this.host.zoom(factor, event.clientX, event.clientY)
  }

  // ----- Transitions -------------------------------------------------------------------

  @transition({ from: GestureState.Idle, to: GestureState.Pressed })
  press() {}

  /** A second pointer: the drag becomes a pinch, from where the two are now. */
  @transition({ from: [GestureState.Pressed, GestureState.Dragging], to: GestureState.Pinching })
  pinch() {
    const [a, b] = [...this.pointers.values()] as [Point, Point]
    this.#pinch = { center: midpoint(a, b), span: Math.max(span(a, b), 1) }
  }

  /** The press moved past the threshold, or the drag or pinch moved on. */
  @transition({
    from: GestureState.Pressed,
    to: GestureState.Dragging,
    guard: (m: GestureMachine) => m.isPastThreshold,
  })
  @transition({ from: GestureState.Dragging })
  @transition({ from: GestureState.Pinching })
  move() {
    if (this.pointers.size >= 2) {
      const [a, b] = [...this.pointers.values()] as [Point, Point]
      const center = midpoint(a, b)
      const distance = Math.max(span(a, b), 1)
      const before = this.#pinch
      this.#pinch = { center, span: distance }
      this.host.drag(center.x - before.center.x, center.y - before.center.y, {
        pan: true,
        pointerType: this.#pointerType,
      })
      this.host.zoom(distance / before.span, center.x, center.y)
      return
    }
    const from = this.#moved ?? this.#start
    const to = this.#last
    this.#moved = to
    this.host.drag(to.x - from.x, to.y - from.y, {
      pan: this.#pan,
      pointerType: this.#pointerType,
    })
  }

  /** Where the last drag step ended, so the next step moves from there. */
  #moved: Point | undefined

  /** One of two pointers went up: the other one drags on from where it is. */
  @transition({ from: GestureState.Pinching, to: GestureState.Dragging })
  unpinch() {
    const [rest] = [...this.pointers.values()] as [Point]
    this.#start = rest
    this.#last = rest
    this.#moved = rest
  }

  /** Every pointer is up: the gesture is over. */
  @transition({
    from: [GestureState.Pressed, GestureState.Dragging, GestureState.Pinching],
    to: GestureState.Idle,
  })
  release() {
    this.#moved = undefined
    this.host.end?.()
  }
}

/** A started `GestureMachine`, stopped when `owner` is destroyed. */
export function gestureMachine(owner: object, host: GestureHost): GestureMachine {
  return machine(owner, new GestureMachine(host))
}
