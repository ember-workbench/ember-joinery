import { Harness } from './harness.ts'
import { hasShellToolbar, shellToolbarOf } from './-private/shell-toolbar.ts'
import type { ShellToolbarHarness } from './shell-toolbar.ts'
import { accessibleName } from './-private/checkable.ts'

type Region = 'title-bar' | 'sidebar' | 'body' | 'status-bar'

/**
 * Reads a `<WindowFrame>` from `@ember-joinery/ember`: what kind of window it is, and its
 * regions.
 *
 *   const frame = new WindowFrameHarness('mail') // <WindowFrame @name="mail">
 *   assert.strictEqual(frame.label, 'Mail')
 *   assert.strictEqual(frame.find(TitleBarHarness).title, 'Mail')
 *
 * The frame wraps the app, so the parts inside it still belong to the components around them;
 * its own regions are found by their `data-jn-window-frame-*` attributes. A page object can
 * extend this class and declare the app's components with `@child`.
 */
export class WindowFrameHarness extends Harness {
  static override component = 'window-frame'

  /** Whether it renders the shell toolbar, the rail at the right (see `@toolbar`). */
  get hasShellToolbar(): boolean {
    return hasShellToolbar(this)
  }

  /** The shell toolbar. Throws when it renders none. */
  get shellToolbar(): ShellToolbarHarness {
    return shellToolbarOf(this)
  }

  #query(region: Region): HTMLElement | null {
    return this.element.querySelector<HTMLElement>(`:scope > [data-jn-window-frame-${region}]`)
  }

  #region(region: Region): HTMLElement {
    const element = this.#query(region)
    if (!element) throw new Error(`Joinery harness: no ${region} in ${this}`)
    return element
  }

  /** Its accessible name: the title (`aria-labelledby`), or its `aria-label`. */
  get label(): string {
    return accessibleName(this.element)
  }

  /** Its `@variant`: `window`, `settings`, `panel` or `hud`. */
  get variant(): string | null {
    return this.element.getAttribute('data-variant')
  }

  /** Whether it fills the viewport, as the root of an app. */
  get isFill(): boolean {
    return this.element.hasAttribute('data-fill')
  }

  /** Whether it has the inactive look. */
  get isInactive(): boolean {
    return this.element.hasAttribute('data-inactive')
  }

  /** Whether the sidebar runs the full height, beside the title bar. */
  get hasFullHeightSidebar(): boolean {
    return this.element.hasAttribute('data-full-height-sidebar')
  }

  /** The title bar region. Throws when it has none. */
  get titleBar(): HTMLElement {
    return this.#region('title-bar')
  }

  /** The sidebar region. Throws when it has none. */
  get sidebar(): HTMLElement {
    return this.#region('sidebar')
  }

  /** The body. Throws when it has none. */
  get body(): HTMLElement {
    return this.#region('body')
  }

  /** The status bar region. Throws when it has none. */
  get statusBar(): HTMLElement {
    return this.#region('status-bar')
  }

  /** Whether it has the region: `title-bar`, `sidebar`, `body` or `status-bar`. */
  has(region: Region): boolean {
    return this.#query(region) !== null
  }
}
