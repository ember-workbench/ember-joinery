import { click, settled } from '@ember/test-helpers'
import { Harness } from './harness.ts'
import type { RailSetName } from './-private/shell-toolbar.ts'
import { accessibleName } from './-private/checkable.ts'
import { animatedProperties } from './-private/motion.ts'

/**
 * Reads the shell toolbar of `@ember-joinery/ember`: the rail that `AppShell`, `WindowFrame`,
 * `SplitView` and `Inspector` render at the right, on a screen with a system rail.
 *
 *   const rail = new AppShellHarness('app').toolbar
 *   assert.deepEqual(rail.items.map(item => item.textContent), ['New post'])
 */
/** The name of a control of the rail: its own, that of its tab list, or its text. */
function nameOf(control: HTMLElement): string {
  return (
    control.getAttribute('aria-label') ??
    control.querySelector('[role="tablist"]')?.getAttribute('aria-label') ??
    accessibleName(control)
  )
}

export class ShellToolbarHarness extends Harness {
  static override component = 'shell-toolbar'

  /** Its accessible name: `Toolbar`, translated. */
  get label(): string {
    return accessibleName(this.element)
  }

  /** The app's own controls at the top of the rail (the `Toolbar` block), in order. */
  get controls(): HTMLElement[] {
    return this.#children('lead')
  }

  /** What the pages put in it with `<ShellToolbarItems>`, in order. */
  get items(): HTMLElement[] {
    return this.#children('items')
  }

  /** The accessible name of each of the app's controls, in order. */
  get controlNames(): string[] {
    return this.controls.map(nameOf)
  }

  /** The accessible name of each item of the pages, in order. */
  get itemNames(): string[] {
    return this.items.map(nameOf)
  }

  /** Where it is: `rail` (in the strip), `floating` (on the content) or `docked` (a column). */
  get chrome(): string | null {
    return this.element.getAttribute('data-chrome')
  }

  /** The set of buttons that shows: `main`, `menu`, `modal` or `none`. */
  get railSet(): RailSetName {
    const on = this.element.querySelector('[data-jn-rail-set][data-on]')
    return (on?.getAttribute('data-jn-rail-set') ?? 'none') as RailSetName
  }

  /** The controls of a set (the one that shows by default), in order. */
  setControls(set: RailSetName = this.railSet): HTMLElement[] {
    const holder = this.element.querySelector(`[data-jn-rail-set="${set}"]`)
    return Array.from(
      holder?.querySelectorAll<HTMLElement>(
        '[data-jn-rail-button], [data-jn-rail-group], [data-jn-rail-tabs], [data-jn-rail-action], [data-slot="sidebar-trigger"]',
      ) ?? [],
    )
      .filter(
        control => !control.parentElement?.closest('[data-jn-rail-group], [data-jn-rail-tabs]'),
      )
      .filter(control => {
        // The app's own controls do not show while the Back control has their place.
        const lead = control.closest('[data-jn-shell-toolbar-lead]')
        return !lead || getComputedStyle(lead).display !== 'none'
      })
  }

  /** The accessible name of each control of a set (the one that shows by default), in order. */
  setControlNames(set: RailSetName = this.railSet): string[] {
    return this.setControls(set).map(nameOf)
  }

  /** Presses the control with this name in the set that shows, as a mouse does. */
  async press(name: string): Promise<void> {
    const control = this.setControls().find(control => nameOf(control) === name)
    if (!control) throw new Error(`Joinery harness: no control "${name}" in ${this}`)
    await click(control)
  }

  /** The Back control of the stack that shows, or `null` at the root of the stack. */
  get backControl(): HTMLElement | null {
    return this.element.querySelector<HTMLElement>('[data-jn-shell-back]')
  }

  /** Goes back one page of the stack that shows. Throws at the root. */
  async back(): Promise<void> {
    const control = this.backControl
    if (!control) throw new Error(`Joinery harness: no Back control in ${this}`)
    await click(control)
  }

  /** The controls that stay in place while the set changes. */
  get kept(): HTMLElement[] {
    return Array.from(this.element.querySelectorAll<HTMLElement>('[data-keep]'))
  }

  /** The accessible name of each control that stays in place, in order. */
  get keptNames(): string[] {
    return this.kept.map(nameOf)
  }

  /** The CSS properties that animate in it now, A–Z. None: no control moves. */
  get animatedProperties(): string[] {
    return animatedProperties(this.element)
  }

  /** Waits until each control is in its place: a control moves on a transition. */
  async moved(): Promise<void> {
    const moves = this.element.getAnimations({ subtree: true })
    // A move that a new change of the set cancels is over too.
    await Promise.allSettled(moves.map(move => move.finished))
  }

  /**
   * Taps a point in the middle of `control` as a touch in the system strip does: the events
   * have `<html>` as their target, and the shell finds the control by its rectangle. With
   * `drag`, the finger moves that far down before it lifts.
   */
  async tap(control: Element, { drag = 0 } = {}): Promise<void> {
    const box = control.getBoundingClientRect()
    const at = { clientX: box.left + box.width / 2, clientY: box.top + box.height / 2 }
    const root = control.ownerDocument.documentElement
    const event = (type: string, y = 0) =>
      root.dispatchEvent(
        new PointerEvent(type, {
          ...at,
          clientY: at.clientY + y,
          bubbles: true,
          pointerType: 'touch',
        }),
      )
    event('pointerdown')
    event('pointerup', drag)
    await settled()
  }

  #children(part: 'lead' | 'items'): HTMLElement[] {
    const holder = this.element.querySelector(`[data-jn-shell-toolbar-${part}]`)
    return Array.from(holder?.children ?? []) as HTMLElement[]
  }
}
