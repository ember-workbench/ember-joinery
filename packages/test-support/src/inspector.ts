import { click, focus } from '@ember/test-helpers'
import { Harness } from './harness.ts'
import { hasShellToolbar, shellToolbarOf } from './-private/shell-toolbar.ts'
import type { ShellToolbarHarness } from './shell-toolbar.ts'
import { pressKey, type KeyModifiers } from './focus.ts'
import { SheetHarness } from './sheet.ts'

function text(element: Element | null): string {
  return (element?.textContent ?? '').replace(/\s+/g, ' ').trim()
}

/**
 * Drives an `<Inspector>` from `@ember-joinery/ember`: reads if its pane is open, reaches its
 * content and its pane, and uses its trigger.
 *
 *   const inspector = new InspectorHarness('document') // <Inspector @name="document">
 *   await inspector.close()
 *   assert.false(inspector.isOpen)
 *
 * In a narrow layout the pane is a sheet: `sheet` is its `SheetHarness`. The inspector wraps the
 * app, so the parts inside it still belong to the components around them; its own elements are
 * found by their `data-jn-inspector-*` attributes.
 */
export class InspectorHarness extends Harness {
  static override component = 'inspector'

  /** Whether it renders the shell toolbar, the rail at the right (see `@toolbar`). */
  get hasShellToolbar(): boolean {
    return hasShellToolbar(this)
  }

  /** The shell toolbar. Throws when it renders none. */
  get shellToolbar(): ShellToolbarHarness {
    return shellToolbarOf(this)
  }

  /** Whether the pane is open: the sheet, in a narrow layout. */
  get isOpen(): boolean {
    return this.element.getAttribute('data-state') === 'open'
  }

  /** Its layout from its two breakpoints: `compact`, `medium` or `expanded`. */
  get layout(): string | null {
    return this.element.getAttribute('data-layout')
  }

  /** Whether it is narrower than its `@compactBreakpoint`, so the pane is a sheet. */
  get isCompact(): boolean {
    return this.element.hasAttribute('data-compact')
  }

  /** Whether the pane is a sheet: in the compact and the medium layout. */
  get isSheet(): boolean {
    return this.isCompact || this.layout === 'medium'
  }

  /** The content it inspects. Throws when it has none. */
  get content(): HTMLElement {
    const content = this.element.querySelector<HTMLElement>(':scope > [data-jn-inspector-content]')
    if (!content) throw new Error(`Joinery harness: no content in ${this}`)
    return content
  }

  /** The pane: the `<aside>`, or the sheet's content in a narrow layout. `null` while closed. */
  get pane(): HTMLElement | null {
    if (this.isSheet) return this.sheet.content
    return this.element.querySelector<HTMLElement>(':scope > [data-jn-inspector-pane]')
  }

  /** The pane's name for assistive technology, or `''` while it is closed. */
  get label(): string {
    return this.isSheet ? this.sheet.label : (this.pane?.getAttribute('aria-label') ?? '')
  }

  /** The text of the pane's `Title`, or `''`. */
  get title(): string {
    return text(this.pane?.querySelector('[data-jn-inspector-title]') ?? null)
  }

  /** The trigger, or `null` when it has none. */
  get trigger(): HTMLElement | null {
    const root = this.element
    return (
      [...root.querySelectorAll<HTMLElement>('[data-jn-inspector-trigger]')].find(
        element => element.closest('[data-jn-inspector]') === root,
      ) ?? null
    )
  }

  /** The sheet that holds the pane in a narrow layout. */
  get sheet(): SheetHarness {
    return this.child(SheetHarness)
  }

  /** The resize handle of a `@resizable` pane, or `null`. */
  get separator(): HTMLElement | null {
    return this.element.querySelector<HTMLElement>(':scope > [data-jn-inspector-separator]')
  }

  /** The open pane's width in CSS pixels. */
  get width(): number {
    return this.pane?.offsetWidth ?? 0
  }

  /** Clicks the trigger. Throws when it has none. */
  async toggle(): Promise<void> {
    const trigger = this.trigger
    if (!trigger) throw new Error(`Joinery harness: no trigger in ${this}`)
    await click(trigger)
  }

  /** Opens the pane with the trigger, if it is closed. */
  async open(): Promise<void> {
    if (!this.isOpen) await this.toggle()
  }

  /** Closes the pane, if it is open: with the trigger, or with Escape for the sheet. */
  async close(): Promise<void> {
    if (!this.isOpen) return
    if (this.isSheet) await this.sheet.pressEscape()
    else await this.toggle()
  }

  /** Focuses the resize handle and presses a key on it: an arrow key, `Home` or `End`. */
  async pressSeparator(key: string, modifiers: KeyModifiers = {}): Promise<void> {
    const separator = this.separator
    if (!separator) throw new Error(`Joinery harness: no resize handle in ${this}`)
    await focus(separator)
    await pressKey(key, modifiers)
  }
}
