import { click, focus, settled } from '@ember/test-helpers'
import { Harness } from './harness.ts'
import { hasShellToolbar, shellToolbarOf } from './-private/shell-toolbar.ts'
import type { ShellToolbarHarness } from './shell-toolbar.ts'
import { pressKey, type KeyModifiers } from './focus.ts'

/** A column of a split view. */
type Column = 'sidebar' | 'content' | 'detail'

const GROUP = ':scope > [data-jn-split-view-group]'

/**
 * Drives a `<SplitView>` from `@ember-joinery/ember`: reaches its columns and separators, reads
 * which columns it shows, and uses its sidebar toggle and its back button.
 *
 *   const view = new SplitViewHarness('mail') // <SplitView @name="mail">
 *   await view.toggleSidebar()
 *   assert.strictEqual(view.visibility, 'double-column')
 *   await view.pressSeparator(0, 'ArrowRight')
 *
 * The view wraps the app, so the parts inside it still belong to the components around them;
 * its own elements are found by their `data-jn-split-view-*` attributes. A page object can
 * extend this class and declare the app's components with `@child`.
 */
export class SplitViewHarness extends Harness {
  static override component = 'split-view'

  /** Whether it renders the shell toolbar, the rail at the right (see `@toolbar`). */
  get hasShellToolbar(): boolean {
    return hasShellToolbar(this)
  }

  /** The shell toolbar. Throws when it renders none. */
  get shellToolbar(): ShellToolbarHarness {
    return shellToolbarOf(this)
  }

  /** Its own elements that match, in order: not those of a split view inside it. */
  #own(selector: string): HTMLElement[] {
    const root = this.element
    return [...root.querySelectorAll<HTMLElement>(selector)].filter(
      element => element.closest('[data-jn-split-view]') === root,
    )
  }

  /** The columns it shows now, in order. A narrow view shows one. */
  get columns(): HTMLElement[] {
    return [
      ...this.element.querySelectorAll<HTMLElement>(`${GROUP} > [data-jn-split-view-column]`),
    ].filter(column => getComputedStyle(column).display !== 'none')
  }

  /** The names of the columns it shows now, in order. */
  get columnNames(): string[] {
    return this.columns.map(column => column.getAttribute('data-jn-split-view-column')!)
  }

  /** Whether it shows the column now. */
  has(column: Column): boolean {
    return this.columnNames.includes(column)
  }

  /** A column that it shows now. Throws when it does not show the column. */
  column(name: Column): HTMLElement {
    const column = this.columns.find(
      element => element.getAttribute('data-jn-split-view-column') === name,
    )
    if (!column) throw new Error(`Joinery harness: no ${name} column shown in ${this}`)
    return column
  }

  /** The sidebar, the first column. Throws when it is not shown. */
  get sidebar(): HTMLElement {
    return this.column('sidebar')
  }

  /** The content, the middle column. Throws when it is not shown. */
  get content(): HTMLElement {
    return this.column('content')
  }

  /** The detail, the last column. Throws when it is not shown. */
  get detail(): HTMLElement {
    return this.column('detail')
  }

  /** A shown column's width in CSS pixels. */
  widthOf(column: Column): number {
    return this.column(column).offsetWidth
  }

  /** Which columns a wide view shows: `all`, `double-column` or `detail-only`. */
  get visibility(): string | null {
    return this.element.getAttribute('data-visibility')
  }

  /** Its `@mode`: `tile`, `overlay` or `displace`. */
  get mode(): string | null {
    return this.element.getAttribute('data-mode')
  }

  /**
   * How it shows its sidebar now: `tiled`, `overlaid`, `displaced` or `hidden`. `null` in a
   * narrow view with `@compactMode="stack"`, where the sidebar is a column of the stack.
   */
  get sidebarLayout(): string | null {
    return this.element.getAttribute('data-sidebar')
  }

  /** Its layout from its two breakpoints: `compact`, `medium` or `expanded`. */
  get layout(): string | null {
    return this.element.getAttribute('data-layout')
  }

  /** Whether it is narrower than its `@compactBreakpoint`, and shows one column at a time. */
  get isCompact(): boolean {
    return this.element.hasAttribute('data-compact')
  }

  /** Its `@compactMode`: `stack` or `overlay`. */
  get compactMode(): string | null {
    return this.element.getAttribute('data-compact-mode')
  }

  /** The column a narrow view shows: `sidebar`, `content` or `detail`. */
  get compactColumn(): string | null {
    return this.element.getAttribute('data-compact-column')
  }

  /** The separators between the columns it shows, in order. */
  get separators(): HTMLElement[] {
    return [
      ...this.element.querySelectorAll<HTMLElement>(`${GROUP} > [data-jn-split-view-separator]`),
    ].filter(separator => getComputedStyle(separator).display !== 'none')
  }

  /** The backdrop behind an overlaid sidebar, or `null`. */
  get backdrop(): HTMLElement | null {
    return this.element.querySelector<HTMLElement>(':scope > [data-jn-split-view-backdrop]')
  }

  /** The sidebar toggle, or `null` (a narrow view has one only with `@compactMode="overlay"`). */
  get sidebarToggle(): HTMLElement | null {
    return this.#own('[data-jn-split-view-toggle]')[0] ?? null
  }

  /**
   * The back button, or `null` (only a narrow view past its first column has one). A narrow
   * view renders every column and hides all but one, so it is the button that shows: the one
   * in the column on screen. A button in a hidden column is not one the user can press.
   */
  get backButton(): HTMLElement | null {
    const buttons = this.#own('[data-jn-split-view-back]')
    return buttons.find(button => button.getClientRects().length > 0) ?? null
  }

  /** Clicks the sidebar toggle. Throws when the view has none. */
  async toggleSidebar(): Promise<void> {
    const toggle = this.sidebarToggle
    if (!toggle) throw new Error(`Joinery harness: no sidebar toggle in ${this}`)
    await click(toggle)
  }

  /** Clicks the back button. Throws when the view has none. */
  async back(): Promise<void> {
    const button = this.backButton
    if (!button) throw new Error(`Joinery harness: no back button in ${this}`)
    await click(button)
  }

  /**
   * Shows a column of a narrow view, as the app does when it calls `showColumn()`. It sends the
   * `joinery:show-column` event, which the view listens for.
   */
  async showColumn(column: Column): Promise<void> {
    this.element.dispatchEvent(new CustomEvent('joinery:show-column', { detail: column }))
    await settled()
  }

  /** Clicks the backdrop of an overlaid sidebar, which closes the sidebar. */
  async pressBackdrop(): Promise<void> {
    const backdrop = this.backdrop
    if (!backdrop) throw new Error(`Joinery harness: no backdrop in ${this}`)
    await click(backdrop)
  }

  /** Focuses a separator and presses a key on it: an arrow key, `Home` or `End`. */
  async pressSeparator(index: number, key: string, modifiers: KeyModifiers = {}): Promise<void> {
    const separator = this.separators[index]
    if (!separator) throw new Error(`Joinery harness: no separator #${index} in ${this}`)
    await focus(separator)
    await pressKey(key, modifiers)
  }
}
