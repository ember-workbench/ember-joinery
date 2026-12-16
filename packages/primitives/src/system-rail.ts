import { tracked } from '@glimmer/tracking'
import { registerDestructor } from '@ember/destroyable'

/**
 * Whether these safe-area insets (in CSS pixels) are a system rail at the right. The iPhone Duo
 * outer screen puts its system controls in a rail at the right, in portrait and in landscape,
 * and Safari gives the rail as the safe area at the right: 84px, with 0 at the left. Other
 * iPhones have no side insets in portrait, and the same inset at each side in landscape. So a
 * large inset at the right only is the rail.
 *
 * shortcut: a shape of the safe areas, not a device check (WebKit gives none); replace it when
 * WebKit gives a real signal.
 */
export function isRailInset(left: number, right: number): boolean {
  return right - left >= 40
}

/** Whether the screen has a system rail. Reading `matches` is reactive. */
export interface SystemRail {
  readonly matches: boolean
}

class Rail implements SystemRail {
  @tracked matches = false
}

/**
 * @deprecated Use `devicePosture()` of `@ember-joinery/primitives/device-posture`. The safe
 * areas do not describe the system strip of the iPhone Duo: its left and right insets are 0 in
 * each posture. The shells do not use this.
 *
 * Whether the screen has a system rail at the right (see `isRailInset`), followed until
 * `parent` is destroyed:
 *
 *   rail = systemRail(this)
 *   get hasRail() { return this.rail.matches }
 *
 * CSS gives the safe areas only through `env()`, so a hidden probe element reads them, again on
 * each `resize` (a turn of the phone is one). `view` is the window to read, the page's by
 * default. Without one (in Node), there is no rail.
 */
export function systemRail(
  parent: object,
  view: Window | undefined = globalThis.window,
): SystemRail {
  const rail = new Rail()
  if (!view) return rail
  const probe = view.document.createElement('div')
  probe.setAttribute('aria-hidden', 'true')
  probe.setAttribute('data-jn-system-rail-probe', '')
  probe.style.cssText =
    'position:fixed;visibility:hidden;pointer-events:none;' +
    'padding-left:env(safe-area-inset-left);padding-right:env(safe-area-inset-right)'
  view.document.body.append(probe)
  const check = () => {
    const style = view.getComputedStyle(probe)
    rail.matches = isRailInset(
      parseFloat(style.paddingLeft) || 0,
      parseFloat(style.paddingRight) || 0,
    )
  }
  check()
  view.addEventListener('resize', check)
  registerDestructor(parent, () => {
    view.removeEventListener('resize', check)
    probe.remove()
  })
  return rail
}
