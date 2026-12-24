import type { TestHooks } from './test-hooks.ts'

/** The numbers of a window: `DevicePostureInput` of `@ember-joinery/primitives/device-posture`. */
export interface DevicePostureEmulationInput {
  installed: boolean
  outerWidth: number
  outerHeight: number
  innerWidth: number
  innerHeight: number
  screenWidth: number
  screenHeight: number
  angle: number
  finePointer: boolean
}

export interface DevicePostureEmulation {
  /** The numbers each `devicePosture()` computes from now, or `undefined` for the real window. */
  readonly input: DevicePostureEmulationInput | undefined
  /** Puts the app in another posture; `undefined` gives the default posture or the real window back. Readers hear it. */
  set(input: DevicePostureEmulationInput | undefined): void
}

/** The Duo, installed: `screen` is 466 × 678 in each posture. */
const duo = (
  outer: [number, number],
  inner: [number, number],
  angle = 0,
): DevicePostureEmulationInput => ({
  installed: true,
  outerWidth: outer[0],
  outerHeight: outer[1],
  innerWidth: inner[0],
  innerHeight: inner[1],
  screenWidth: 466,
  screenHeight: 678,
  angle,
  finePointer: false,
})

/** At launch the page has the size of `screen`, not its true size. */
const SCREEN: [number, number] = [466, 678]

/**
 * Ready-made inputs for `setupDevicePosture` and `postureOf`, as measured on the iPhone Duo. The
 * `…Launch` ones are the first seconds of the installed app, before the page has its true size.
 */
export const POSTURE_INPUTS = {
  closedPortrait: duo([466, 678], [382, 678]),
  closedPortraitLaunch: duo([466, 678], SCREEN),
  /** Closed in landscape, the strip at the right. */
  closedLandscapeRight: duo([678, 466], [594, 466], 270),
  closedLandscapeRightLaunch: duo([678, 466], SCREEN, 270),
  /** Closed in landscape, turned the other way: the strip at the left. */
  closedLandscapeLeft: duo([678, 466], [594, 466], 90),
  closedLandscapeLeftLaunch: duo([678, 466], SCREEN, 90),
  openLandscape: duo([951, 669], [867, 669]),
  openLandscapeLaunch: duo([951, 669], SCREEN),
  /** Open in portrait: no strip. */
  openPortrait: duo([669, 951], [669, 869]),
  openPortraitLaunch: duo([669, 951], SCREEN),
  /** Safari on the closed Duo: the strip holds Safari's own buttons. */
  safariClosed: { ...duo([466, 678], [382, 580]), installed: false },
  /** A phone that is not a Duo, in a browser tab. */
  phone: {
    installed: false,
    outerWidth: 390,
    outerHeight: 844,
    innerWidth: 390,
    innerHeight: 844,
    screenWidth: 390,
    screenHeight: 844,
    angle: 0,
    finePointer: false,
  },
  /** A phone that is not a Duo, as the installed app: no strip, so the controls float. */
  phoneInstalled: {
    installed: true,
    outerWidth: 390,
    outerHeight: 844,
    innerWidth: 390,
    innerHeight: 844,
    screenWidth: 390,
    screenHeight: 844,
    angle: 0,
    finePointer: false,
  },
  /** A desktop browser, with a mouse. */
  desktop: {
    installed: false,
    outerWidth: 1440,
    outerHeight: 900,
    innerWidth: 1440,
    innerHeight: 800,
    screenWidth: 1440,
    screenHeight: 900,
    angle: 0,
    finePointer: true,
  },
} satisfies Record<string, DevicePostureEmulationInput>

const FLAG = 'JOINERY_DEVICE_POSTURE'

let fallback: DevicePostureEmulationInput | undefined

/**
 * The posture of each test that sets none, and of `set(undefined)`. Without it, such a test has
 * the real window, and a browser with no mouse (a CI runner) is a phone there. Call it one time
 * before the tests start, with `POSTURE_INPUTS.desktop`. `undefined` gives the real window back.
 */
export function setDefaultDevicePosture(input: DevicePostureEmulationInput | undefined): void {
  fallback = input
  apply(undefined)
}

/** Sets the flag that `devicePosture()` reads, and tells the readers. */
function apply(next: DevicePostureEmulationInput | undefined): void {
  const global = globalThis as Record<string, unknown>
  const input = next ?? fallback
  if (input) global[FLAG] = input
  else delete global[FLAG]
  window.dispatchEvent(new Event('resize'))
}

/**
 * Puts each test of a module in a device posture. `devicePosture()` computes from
 * `globalThis.JOINERY_DEVICE_POSTURE` when it is set; the emulation sets it and sends `resize`,
 * as a turn of the phone does. After each test it gives the default posture back
 * (`setDefaultDevicePosture`), or the real window when there is none.
 *
 *   module('posts on the closed Duo', function (hooks) {
 *     setupRenderingTest(hooks)
 *     const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)
 *
 *     test('the phone opens', async function (assert) {
 *       posture.set(POSTURE_INPUTS.openPortrait)
 *       await settled()
 *     })
 *   })
 */
export function setupDevicePosture(
  hooks: TestHooks,
  input: DevicePostureEmulationInput,
): DevicePostureEmulation {
  const global = globalThis as Record<string, unknown>

  const set = apply

  hooks.beforeEach(() => set(input))
  hooks.afterEach(() => set(undefined))

  return {
    get input() {
      return global[FLAG] as DevicePostureEmulationInput | undefined
    },
    set,
  }
}
