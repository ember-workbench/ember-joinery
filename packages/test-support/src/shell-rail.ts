import { click } from '@ember/test-helpers'
import { Harness } from './harness.ts'
import { pressAsBrowser } from './-private/menu.ts'
import { accessibleName } from './-private/checkable.ts'
import { animatedProperties, motionEnd } from './-private/motion.ts'

/** A control of the shell rail: `RailButton` of `@ember-joinery/ember`. */
export class RailButtonHarness extends Harness {
  static override component: string | readonly string[] = 'rail-button'

  /** Its accessible name: its `@label`. */
  get label(): string {
    return accessibleName(this.element)
  }

  /** Whether the rail keeps it in place while the set changes. */
  get isKept(): boolean {
    return this.element.hasAttribute('data-keep')
  }

  /** Presses it, as a mouse or a keyboard does. */
  async press(): Promise<void> {
    await click(this.element)
  }
}

/** The main action of the rail: `RailAction` of `@ember-joinery/ember`. */
export class RailActionHarness extends RailButtonHarness {
  static override component = 'rail-action'
}

/** One pill of commands in the rail: `RailGroup` of `@ember-joinery/ember`. */
export class RailGroupHarness extends Harness {
  static override component = 'rail-group'

  /** Its accessible name: its `@label`. */
  get label(): string {
    return accessibleName(this.element)
  }

  /** The names of its commands, in order. The trigger of its context menu is the last. */
  get commands(): string[] {
    return Array.from(this.element.querySelectorAll('button'), accessibleName)
  }

  /** The button that opens its context menu. Throws when the group has no menu. */
  get menuTrigger(): HTMLElement {
    const trigger = this.element.querySelector<HTMLElement>('[data-jn-rail-menu-trigger]')
    if (!trigger) throw new Error(`Joinery harness: no context menu in ${this}`)
    return trigger
  }

  /** Its context menu, or `null` while it is closed. It is in the shell, not in the group. */
  get menu(): HTMLElement | null {
    const id = this.menuTrigger.getAttribute('aria-controls')
    return id ? this.element.ownerDocument.getElementById(id) : null
  }

  /** Whether its context menu is open. */
  get isMenuOpen(): boolean {
    return this.menuTrigger.getAttribute('aria-expanded') === 'true'
  }

  /** Opens or closes its context menu. */
  async toggleMenu(): Promise<void> {
    await pressAsBrowser(this.menuTrigger)
  }

  /** The button of the command with this name. Throws when the group has none. */
  command(name: string): HTMLElement {
    const button = Array.from(this.element.querySelectorAll('button')).find(
      button => accessibleName(button) === name,
    )
    if (!button) throw new Error(`Joinery harness: no command "${name}" in ${this}`)
    return button
  }

  /** Runs the command with this name: presses its button, as a mouse does. */
  async run(name: string): Promise<void> {
    await click(this.command(name))
  }

  /** The rows of its context menu, in order. It has none while the menu is closed. */
  get menuRows(): HTMLElement[] {
    return Array.from(this.menu?.querySelectorAll<HTMLElement>('[role="menuitem"]') ?? [])
  }

  /** The name of each row of its context menu, in order. */
  get menuItems(): string[] {
    return this.menuRows.map(accessibleName)
  }

  /** Picks the row with this name in its context menu. */
  async pick(name: string): Promise<void> {
    const row = this.menuRows.find(row => accessibleName(row) === name)
    if (!row) throw new Error(`Joinery harness: no row "${name}" in the menu of ${this}`)
    await click(row)
  }
}

/** The tabs of the rail: `RailTabs` of `@ember-joinery/ember`. */
export class RailTabsHarness extends Harness {
  static override component = 'rail-tabs'

  /** Its tabs, in order. */
  get tabs(): HTMLElement[] {
    return Array.from(this.element.querySelectorAll<HTMLElement>('[role="tab"]'))
  }

  /** The name of the selected tab, or `''`. */
  get selected(): string {
    const tab = this.tabs.find(tab => tab.getAttribute('aria-selected') === 'true')
    return tab ? accessibleName(tab) : ''
  }

  /** The name of each locked tab (`@locked`), in order. A press on one chooses nothing. */
  get locked(): string[] {
    return this.tabs.filter(tab => tab.getAttribute('aria-disabled') === 'true').map(accessibleName)
  }

  /** The pill that holds the tabs: the tab list. */
  get pill(): HTMLElement {
    return this.element.querySelector<HTMLElement>('[role="tablist"]')!
  }

  /** The mark of the chosen tab: one circle that moves. `null` on a desktop, which has none. */
  get mark(): HTMLElement | null {
    const mark = this.element.querySelector<HTMLElement>('[data-jn-rail-tabs-mark]')
    return mark && getComputedStyle(mark).display !== 'none' ? mark : null
  }

  /** The CSS properties that animate in it now, A–Z: `transform` while the mark moves. */
  get animatedProperties(): string[] {
    return animatedProperties(this.element)
  }

  /** Waits until the mark is on the chosen tab: it moves on a spring. */
  async moved(): Promise<void> {
    await motionEnd(this.element)
  }

  /** Selects the tab with this name. */
  async select(name: string): Promise<void> {
    const tab = this.tabs.find(tab => accessibleName(tab) === name)
    if (!tab) throw new Error(`Joinery harness: no tab "${name}" in ${this}`)
    await click(tab)
  }
}

/**
 * A surface of the shell: `shell.Sheet`, `shell.TakeOver`, `shell.Modal` or `shell.Menu`. Find
 * it by its `@name`. It exists only while it is open or closes: a surface that stays rendered
 * while closed (`@forceMount`) is no surface for the harness then.
 *
 *   const sheet = new ShellSurfaceHarness('new-post')
 *   assert.true(sheet.exists)
 *   assert.strictEqual(sheet.kind, 'sheet')
 */
export class ShellSurfaceHarness extends Harness {
  static override component = 'shell-surface'

  /** `sheet`, `takeOver`, `modal` or `menu`. */
  get kind(): string | null {
    return this.element.getAttribute('data-kind')
  }

  /** Whether it is open. `false` while it animates out. */
  get isOpen(): boolean {
    return this.exists && this.element.getAttribute('data-state') === 'open'
  }

  /** Its accessible name: its `@label`. */
  get label(): string {
    return accessibleName(this.element)
  }

  /** The box that holds its content. It has the width of the page. */
  get inner(): HTMLElement {
    return this.element.querySelector<HTMLElement>('[data-jn-shell-surface-inner]')!
  }

  /** The name of each button in it, in order. */
  get buttons(): string[] {
    return Array.from(this.element.querySelectorAll('button'), accessibleName)
  }

  /** Presses its button with this name, as a mouse does. */
  async press(name: string): Promise<void> {
    const button = Array.from(this.element.querySelectorAll('button')).find(
      button => accessibleName(button) === name,
    )
    if (!button) throw new Error(`Joinery harness: no button "${name}" in ${this}`)
    await click(button)
  }

  /** Whether focus is in it. */
  get hasFocus(): boolean {
    return this.element.contains(this.element.ownerDocument.activeElement)
  }

  /** Waits until it has its full size: it grows from its button when it opens. */
  async grown(): Promise<void> {
    await Promise.all(this.element.getAnimations().map(animation => animation.finished))
  }

  /**
   * The CSS properties that animate in it now, A–Z. A surface grows with `clip-path` and
   * `opacity`: a property of the layout (`top`, `width`) here means a layout on each frame.
   */
  get animatedProperties(): string[] {
    return animatedProperties(this.element)
  }

  /**
   * The circle that it grows from, in the box of the shell: the middle of the control that
   * opened it, and its radius. `null` when it grows from its own middle.
   */
  get origin(): { x: number; y: number; radius: number } | null {
    const read = (name: string) => parseFloat(this.element.style.getPropertyValue(name))
    const [x, y, radius] = [read('--jn-from-x'), read('--jn-from-y'), read('--jn-from-r')]
    return Number.isNaN(x) ? null : { x, y: y!, radius: radius! }
  }

  /** Its own choice for the rail backdrop (`@railBackdrop`), or `null`. */
  get railBackdrop(): string | null {
    return this.element.getAttribute('data-rail-backdrop')
  }
}

/** The splash of the shell: `shell.Splash`. It is rendered until the app is ready. */
export class ShellSplashHarness extends Harness {
  static override component = 'shell-splash'
}
