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

/** What takes a touch in the strip: `RAIL_TARGETS` of `@ember-joinery/primitives/shell`. */
const STRIP_TARGETS = ':is(button, a[href], [role="tab"]):not(:disabled)'

/** How the box of the app's own controls shows, when the control is one of them. */
function leadDisplay(control: Element): string | undefined {
  const lead = control.closest('[data-jn-shell-toolbar-lead]')
  return lead ? getComputedStyle(lead).display : undefined
}

/** Whether the control is one of the app's own, while the Back control has their place. */
const hiddenLead = (control: Element) => leadDisplay(control) === 'none'

/**
 * Whether the control is one of the app's own, and they float on the page (open in landscape):
 * their box is then a box of its own, not a part of the column of the rail.
 */
const floatingLead = (control: Element) => (leadDisplay(control) ?? 'contents') !== 'contents'

/** The middle of a control on the screen. */
function middleOf(control: Element): [x: number, y: number] {
  const box = control.getBoundingClientRect()
  return [box.left + box.width / 2, box.top + box.height / 2]
}

/**
 * Whether the control is the top element at its middle: a touch there gets to it. A point out
 * of the window has no element, so the box of the tests scrolls first to show the control.
 */
function onTop(control: Element): boolean {
  control.scrollIntoView({ block: 'nearest', inline: 'nearest' })
  return control.contains(control.ownerDocument.elementFromPoint(...middleOf(control)))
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
    return (
      Array.from(
        holder?.querySelectorAll<HTMLElement>(
          '[data-jn-rail-button], [data-jn-rail-group], [data-jn-rail-tabs], [data-jn-rail-action], [data-slot="sidebar-trigger"]',
        ) ?? [],
      )
        .filter(
          control => !control.parentElement?.closest('[data-jn-rail-group], [data-jn-rail-tabs]'),
        )
        // The app's own controls do not show while the Back control has their place, and the
        // Back control does not show while a split shows its two sides.
        .filter(control => !hiddenLead(control) && getComputedStyle(control).display !== 'none')
    )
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

  /**
   * The Back control of the stack that shows, or `null` at the root of the stack, and while a
   * `ShellSplit` shows its two sides.
   */
  get backControl(): HTMLElement | null {
    const control = this.element.querySelector<HTMLElement>('[data-jn-shell-back]')
    return control && getComputedStyle(control).display !== 'none' ? control : null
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

  /**
   * The name of each control of the set that shows which a touch in the strip cannot reach: it
   * is not in the strip, or it is not the top element at its middle. None when the rail is
   * right. It reads the screen, not the DOM: on a device the rail was empty while the DOM had
   * its controls. With no strip (`chrome` is not `rail`), each control is a fault. Open in
   * landscape, the app's own controls float on the page: those must only be on top.
   */
  get stripFaults(): string[] {
    const strip = this.chrome === 'rail' ? this.element.getBoundingClientRect() : undefined
    return this.#targets
      .filter(control => {
        const [x] = middleOf(control)
        const inStrip = strip && (floatingLead(control) || (x >= strip.left && x <= strip.right))
        return !inStrip || !onTop(control)
      })
      .map(accessibleName)
  }

  /**
   * The name of each floating control of the set that shows which a touch cannot reach: it is
   * not the top element at its middle. None when the controls are right. On a phone, a bar at
   * the top of the page was over the menu button, and took its touch. With the rail in the
   * strip or with a bar (`chrome` is not `floating`), each control is a fault.
   */
  get floatingFaults(): string[] {
    const floats = this.chrome === 'floating'
    return this.#targets.filter(control => !floats || !onTop(control)).map(accessibleName)
  }

  /** What takes a touch in the set that shows. */
  get #targets(): HTMLElement[] {
    return Array.from(
      this.element.querySelectorAll<HTMLElement>(`[data-jn-rail-set][data-on] ${STRIP_TARGETS}`),
    ).filter(control => getComputedStyle(control).display !== 'none' && !hiddenLead(control))
  }

  #children(part: 'lead' | 'items'): HTMLElement[] {
    const holder = this.element.querySelector(`[data-jn-shell-toolbar-${part}]`)
    return Array.from(holder?.children ?? []) as HTMLElement[]
  }
}

/**
 * The debug line of a shell: `ShellReadout` of `@ember-joinery/ember`.
 *
 *   assert.true(new ShellReadoutHarness().line.includes('main*:5'))
 */
export class ShellReadoutHarness extends Harness {
  static override component = 'shell-readout'

  /**
   * Its line: the posture, the surface, the widths of the window, and each rail set. It is as
   * much as 500 ms old: wait for the text that the test needs (`waitUntil`).
   */
  get line(): string {
    return this.element.textContent
  }
}
