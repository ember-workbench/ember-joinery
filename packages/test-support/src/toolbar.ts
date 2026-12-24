import { focus } from '@ember/test-helpers'
import { Harness } from './harness.ts'
import { pressKey, type KeyModifiers } from './focus.ts'
import { accessibleName } from './-private/checkable.ts'

/**
 * Drives a `<Toolbar>` from `@ember-joinery/ember`: its controls (each element with the
 * toolbar's `item` modifier), which one Tab stops on, and the keys that move between them.
 *
 *   const toolbar = new ToolbarHarness('format') // <Toolbar @name="format">
 *   assert.deepEqual(toolbar.labels, ['Bold', 'Italic', 'Share'])
 *   await toolbar.focus()
 *   await toolbar.press('ArrowRight')
 *   assert.strictEqual(toolbar.focusedLabel, 'Italic')
 */
export class ToolbarHarness extends Harness {
  static override component = 'toolbar'

  /** Its accessible name: `aria-label` or `aria-labelledby`. */
  get label(): string {
    return accessibleName(this.element)
  }

  /** Its orientation (`aria-orientation`): `horizontal` or `vertical`. */
  get orientation(): string | null {
    return this.element.getAttribute('aria-orientation')
  }

  /** Its `@size`: `sm`, `default` or `lg`. */
  get size(): string | null {
    return this.element.getAttribute('data-size')
  }

  /** Its controls, in order: every element with the toolbar's `item` modifier. */
  get controls(): HTMLElement[] {
    return [...this.element.querySelectorAll<HTMLElement>('[tabindex]')].filter(
      control => control !== this.element,
    )
  }

  /** Each control's accessible name, in order. */
  get labels(): string[] {
    return this.controls.map(control => accessibleName(control))
  }

  /** The control Tab enters the toolbar on, or `null` before any has had focus. */
  get tabStop(): HTMLElement | null {
    return this.controls.find(control => control.getAttribute('tabindex') === '0') ?? null
  }

  /** The control with focus, or `null`. */
  get focused(): HTMLElement | null {
    const active = this.element.ownerDocument.activeElement
    return this.controls.find(control => control === active) ?? null
  }

  /** The accessible name of the control with focus, or `''`. */
  get focusedLabel(): string {
    const focused = this.focused
    return focused ? accessibleName(focused) : ''
  }

  /** Its groups, in order. */
  get groups(): HTMLElement[] {
    return this.parts('group')
  }

  /** Its separators, in order. */
  get separators(): HTMLElement[] {
    return this.parts('separator')
  }

  /** Focuses the toolbar as Tab does: the control last focused, or the first. */
  async focus(): Promise<void> {
    await focus(this.tabStop ?? this.controls[0]!)
  }

  /** Presses a key on the focused control: an arrow, Home or End moves focus. */
  async press(key: string, modifiers: KeyModifiers = {}): Promise<void> {
    await pressKey(key, modifiers)
  }
}
