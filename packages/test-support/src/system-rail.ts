import type { TestHooks } from './test-hooks.ts'
import { POSTURE_INPUTS, setupDevicePosture } from './device-posture.ts'

export interface SystemRailEmulation {
  /** Whether the emulated screen has a system rail now. */
  readonly matches: boolean
  /** Gives the screen the Duo's rail (`true`) or takes it away (`false`). Listeners hear it. */
  set(matches: boolean): void
}

/**
 * @deprecated Use `setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)`. The safe areas do
 * not describe the system strip of the iPhone Duo, so the shells read the device posture now.
 * This puts the test on the closed Duo in portrait (`true`) or gives the real window back.
 */
export function setupSystemRail(
  hooks: TestHooks,
  options: { matches?: boolean } = {},
): SystemRailEmulation {
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)
  const set = (matches: boolean) => posture.set(matches ? POSTURE_INPUTS.closedPortrait : undefined)
  // After the posture's own hook, which puts the test on the Duo.
  if (options.matches === false) hooks.beforeEach(() => set(false))
  return {
    get matches() {
      return posture.input !== undefined
    },
    set,
  }
}
