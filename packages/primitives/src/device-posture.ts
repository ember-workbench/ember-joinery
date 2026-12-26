import { tracked } from '@glimmer/tracking'
import { registerDestructor } from '@ember/destroyable'

// shortcut: the sizes of the iPhone Duo, measured on the device, stand in for a device check
// (WebKit gives none); replace them when WebKit gives a real signal.
/** The width of the system strip beside the page on the Duo. */
const DUO_STRIP = 84
/** The outer size of each Duo posture, as width × height. */
const DUO_POSTURES = {
  '466x678': 'closedPortrait',
  '678x466': 'closedLandscape',
  '951x669': 'openLandscape',
  '669x951': 'openPortrait',
} as const
/** A gap between the outer width and the page width in this range is a strip. */
const MIN_STRIP_GAP = 40
const MAX_STRIP_GAP = 200
/** Where the first button of the rail starts, from the top, for each posture. */
const RAIL_TOP_CLOSED_PORTRAIT = 174
const RAIL_TOP_CLOSED_LANDSCAPE = 82
const RAIL_TOP_OPEN = 124
/** Where the last button of the rail ends, from the bottom. */
const RAIL_BOTTOM = 25

/** The axis of the rail is this far from the page edge: the centre line of the system clock. */
export const RAIL_CENTRE_LINE = 36

/** How frequently the reader looks for a change by itself. It does not stop. */
const WATCH_INTERVAL = 400

/** How the device is held. `phone` and `desktop` are each device that is not a Duo. */
export type Posture =
  'closedPortrait' | 'closedLandscape' | 'openLandscape' | 'openPortrait' | 'phone' | 'desktop'

/** What `postureOf` computes from: the numbers of the window, as plain data. */
export interface DevicePostureInput {
  /** The app runs from the home screen (`display-mode: standalone`), not in a browser tab. */
  installed: boolean
  outerWidth: number
  outerHeight: number
  innerWidth: number
  innerHeight: number
  /** `screen.width`. */
  screenWidth: number
  /** `screen.height`. */
  screenHeight: number
  /** `screen.orientation.angle`, in degrees. */
  angle: number
  /** The device has a mouse: `(hover: hover) and (pointer: fine)`. */
  finePointer: boolean
}

export interface DevicePosture {
  host: 'browser' | 'installed'
  posture: Posture
  /** The width of the system strip beside the page that the app can draw in, or 0. */
  strip: number
  stripSide: 'none' | 'right' | 'left'
  /** The width of the page without the strip. */
  pageWidth: number
  /** The true height of the page. */
  height: number
  /** `false` at launch, while the page does not have its true size yet. */
  settled: boolean
  /** Where the controls go: a rail in the strip, floating controls, or a standard bar. */
  chrome: 'rail' | 'floating' | 'bar'
  /** Where the first button of the rail starts, from the top. */
  railTop: number
  /** Where the last button of the rail ends, from the bottom. */
  railBottom: number
}

/** The width of the strip, and whether the page has its true size. */
function stripOf(
  input: DevicePostureInput,
  posture: Posture,
  isDuo: boolean,
): { strip: number; settled: boolean } {
  const { installed, innerWidth, innerHeight } = input
  const gap = input.outerWidth - innerWidth
  const atScreenSize = innerWidth === input.screenWidth && innerHeight === input.screenHeight
  if (gap >= MIN_STRIP_GAP && gap <= MAX_STRIP_GAP) {
    return { strip: installed ? gap : 0, settled: true }
  }
  // No strip here, but the page is as small as the screen until it settles.
  if (posture === 'openPortrait') return { strip: 0, settled: !atScreenSize }
  if (isDuo && (gap === 0 || atScreenSize)) return { strip: DUO_STRIP, settled: false }
  return { strip: 0, settled: true }
}

function railTopOf(posture: Posture): number {
  if (posture === 'openLandscape' || posture === 'openPortrait') return RAIL_TOP_OPEN
  if (posture === 'closedLandscape') return RAIL_TOP_CLOSED_LANDSCAPE
  return RAIL_TOP_CLOSED_PORTRAIT
}

function stripSideOf(strip: number, posture: Posture, angle: number): DevicePosture['stripSide'] {
  if (strip === 0) return 'none'
  return posture === 'closedLandscape' && angle === 90 ? 'left' : 'right'
}

function chromeOf(strip: number, posture: Posture): DevicePosture['chrome'] {
  if (strip) return 'rail'
  return posture === 'desktop' ? 'bar' : 'floating'
}

/**
 * The posture of the device, from the numbers of its window. The strip is the gap between the
 * outer width and the page width. In a browser the strip holds the browser's own buttons, so the
 * page has none.
 *
 * For 0.4 s to 10 s after launch, the installed app's page has the size of `screen` in each
 * posture. The outer size is true from the start, so the outer size decides in that time.
 */
export function postureOf(input: DevicePostureInput): DevicePosture {
  const { installed, outerWidth, outerHeight, innerWidth, innerHeight } = input
  // In a browser tab the outer size says nothing: only the installed app has a Duo posture.
  const duo = installed
    ? (DUO_POSTURES as Record<string, Posture | undefined>)[`${outerWidth}x${outerHeight}`]
    : undefined
  const posture = duo ?? (!installed && input.finePointer ? 'desktop' : 'phone')
  const { strip, settled } = stripOf(input, posture, duo !== undefined)

  return {
    host: installed ? 'installed' : 'browser',
    posture,
    strip,
    stripSide: stripSideOf(strip, posture, input.angle),
    pageWidth: strip ? outerWidth - strip : innerWidth,
    // Open in portrait, 100dvh is 82 px short of the screen: the outer height is the true one.
    height: installed ? outerHeight : innerHeight,
    settled,
    chrome: chromeOf(strip, posture),
    railTop: railTopOf(posture),
    railBottom: RAIL_BOTTOM,
  }
}

/** The parts of a window that `devicePosture` reads. A test can give its own. */
export interface PostureView {
  readonly innerWidth: number
  readonly innerHeight: number
  readonly outerWidth: number
  readonly outerHeight: number
  readonly screen: {
    readonly width: number
    readonly height: number
    readonly orientation?: {
      readonly angle: number
      addEventListener(type: 'change', listener: () => void): void
      removeEventListener(type: 'change', listener: () => void): void
    }
  }
  /** iOS sets `standalone` on it for an installed app. */
  readonly navigator: object
  /** The reader ignores a reading while this is hidden, and reads when it shows again. */
  readonly document?: {
    readonly visibilityState: string
    addEventListener(type: 'visibilitychange', listener: () => void): void
    removeEventListener(type: 'visibilitychange', listener: () => void): void
  }
  readonly visualViewport?: {
    addEventListener(type: 'resize', listener: () => void): void
    removeEventListener(type: 'resize', listener: () => void): void
  } | null
  matchMedia(query: string): { readonly matches: boolean }
  addEventListener(type: 'resize' | 'orientationchange', listener: () => void): void
  removeEventListener(type: 'resize' | 'orientationchange', listener: () => void): void
  setInterval(handler: () => void, timeout: number): number
  clearInterval(id: number): void
}

/** The numbers of `view`, for `postureOf`. */
export function readPostureInput(view: PostureView): DevicePostureInput {
  const { navigator } = view
  return {
    installed:
      view.matchMedia('(display-mode: standalone)').matches ||
      ('standalone' in navigator && navigator.standalone === true),
    outerWidth: view.outerWidth,
    outerHeight: view.outerHeight,
    innerWidth: view.innerWidth,
    innerHeight: view.innerHeight,
    screenWidth: view.screen.width,
    screenHeight: view.screen.height,
    angle: view.screen.orientation?.angle ?? 0,
    finePointer: view.matchMedia('(hover: hover) and (pointer: fine)').matches,
  }
}

declare global {
  /**
   * Set, each `devicePosture()` computes from this and not from its window, from the next
   * `resize` on. Tests (`setupDevicePosture`) and device simulators set it.
   */
  var JOINERY_DEVICE_POSTURE: DevicePostureInput | undefined
}

/** The posture of the device. Reading `current` is reactive. */
export interface TrackedDevicePosture {
  readonly current: DevicePosture
}

/** Used where there is no window (in Node). */
const NO_WINDOW: DevicePostureInput = {
  installed: false,
  outerWidth: 0,
  outerHeight: 0,
  innerWidth: 0,
  innerHeight: 0,
  screenWidth: 0,
  screenHeight: 0,
  angle: 0,
  finePointer: false,
}

class Reader implements TrackedDevicePosture {
  @tracked current: DevicePosture

  constructor(current: DevicePosture) {
    this.current = current
  }
}

/**
 * The posture of the device (see `postureOf`), followed until `parent` is destroyed:
 *
 *   posture = devicePosture(this)
 *   get hasRail() { return this.posture.current.chrome === 'rail' }
 *
 * It reads `view` (the page's window by default) again on each `resize`, each turn of the device
 * (`orientationchange`, and `change` of `screen.orientation`), each `resize` of the visual
 * viewport, and when the document shows again. iOS does not always send an event when it gives
 * or takes the strip (a fold, a turn, the end of the launch), so it also reads each 400 ms, for
 * as long as `parent` lives. A look that finds no change costs one comparison and renders nothing.
 *
 * It ignores a reading while the document is hidden: in the app switcher, iOS gives the page the
 * whole width for a moment. With `null` for `view` (in Node), it reads nothing.
 */
export function devicePosture(
  parent: object,
  view: PostureView | null = globalThis.window ?? null,
): TrackedDevicePosture {
  const read = () =>
    postureOf(globalThis.JOINERY_DEVICE_POSTURE ?? (view ? readPostureInput(view) : NO_WINDOW))
  const reader = new Reader(read())
  if (!view) return reader
  const check = () => {
    if (view.document?.visibilityState === 'hidden') return
    const next = read()
    // A new object only for a change: a look that finds nothing new must not render again.
    if (JSON.stringify(next) !== JSON.stringify(reader.current)) reader.current = next
  }
  const watch = view.setInterval(check, WATCH_INTERVAL)
  view.addEventListener('resize', check)
  view.addEventListener('orientationchange', check)
  view.screen.orientation?.addEventListener('change', check)
  view.visualViewport?.addEventListener('resize', check)
  view.document?.addEventListener('visibilitychange', check)
  registerDestructor(parent, () => {
    view.clearInterval(watch)
    view.removeEventListener('resize', check)
    view.removeEventListener('orientationchange', check)
    view.screen.orientation?.removeEventListener('change', check)
    view.visualViewport?.removeEventListener('resize', check)
    view.document?.removeEventListener('visibilitychange', check)
  })
  return reader
}
