import { click } from '@ember/test-helpers'
import { Harness } from './harness.ts'
import { hasShellToolbar, shellToolbarOf } from './-private/shell-toolbar.ts'
import { animatedProperties } from './-private/motion.ts'
import type { ShellToolbarHarness } from './shell-toolbar.ts'

function text(element: Element | null): string {
  return (element?.textContent ?? '').replace(/\s+/g, ' ').trim()
}

/**
 * Drives an `<AppShell>` from `@ember-joinery/ember`: reaches its regions, reads how it is laid
 * out, and follows its skip link.
 *
 *   const shell = new AppShellHarness()
 *   assert.strictEqual(shell.layout, 'default')
 *   await shell.skipToMain()
 *   assert.true(shell.mainHasFocus)
 *
 * The shell wraps the app, so the parts inside it still belong to the components around them;
 * its own regions are found by their `data-jn-app-shell-*` attributes. A page object can extend
 * this class and declare the app's components with `@child`.
 */
export class AppShellHarness extends Harness {
  static override component = 'app-shell'

  /** Whether it renders the shell toolbar, the rail at the right (see `@toolbar`). */
  get hasShellToolbar(): boolean {
    return hasShellToolbar(this)
  }

  /** The shell toolbar. Throws when it renders none. */
  get shellToolbar(): ShellToolbarHarness {
    return shellToolbarOf(this)
  }

  /** Where its controls go: `rail`, `floating`, `docked` or `bar`. */
  get chrome(): string | null {
    return this.element.getAttribute('data-chrome')
  }

  /** The posture of the device, as `devicePosture()` names it. */
  get posture(): string | null {
    return this.element.getAttribute('data-posture')
  }

  /** The side of the system strip: `right`, `left` or `none`. */
  get stripSide(): string | null {
    return this.element.getAttribute('data-strip-side')
  }

  /** What the rail draws under its buttons: `none` or `mirror` (`@railBackdrop`). */
  get railBackdrop(): string | null {
    return this.element.getAttribute('data-rail-backdrop')
  }

  /** The mirror of the rail (`@railBackdrop="mirror"`), or `null`. It is inert. */
  get mirror(): HTMLElement | null {
    return this.element.querySelector<HTMLElement>(':scope > [data-jn-shell-mirror]')
  }

  /** The copy of the content in the mirror, or `null`. */
  get mirrorCopy(): HTMLElement | null {
    return this.mirror?.querySelector<HTMLElement>('[data-jn-shell-mirror-copy]') ?? null
  }

  /** The canvas of the mirror, for a `@railBackdropSource` that is a video or an image. */
  get mirrorMedia(): HTMLCanvasElement | null {
    return this.mirror?.querySelector('[data-jn-shell-mirror-media]') ?? null
  }

  /**
   * The height in pixels of the fade over the top and the bottom edge of the content
   * (`@scrollFade`): 0 for an edge with none. The fades are over the content, not a mask on it.
   */
  get scrollFade(): { top: number; bottom: number } {
    const height = (pseudo: string) => {
      const style = getComputedStyle(this.element, pseudo)
      return style.content === 'none' || !style.backgroundImage.includes('gradient')
        ? 0
        : parseFloat(style.height) || 0
    }
    return { top: height('::before'), bottom: height('::after') }
  }

  /**
   * The CSS properties that animate now in the shell, A–Z. The shell moves with `transform`,
   * `opacity` and `clip-path`: a property of the layout (`top`, `width`) here means a layout
   * on each frame.
   */
  get animatedProperties(): string[] {
    return animatedProperties(this.element)
  }

  /** Whether it uses plain fades and no springs (`prefers-reduced-motion`, or `@motion`). */
  get reducedMotion(): boolean {
    return this.motion !== 'full'
  }

  /** How much it moves: `full`, `reduced` (plain fades) or `none` (`@motion`). */
  get motion(): 'full' | 'reduced' | 'none' {
    const motion = this.element.getAttribute('data-motion')
    return motion === 'reduced' || motion === 'none' ? motion : 'full'
  }

  #query(region: string): HTMLElement | null {
    return this.element.querySelector<HTMLElement>(`:scope > [data-jn-app-shell-${region}]`)
  }

  #region(region: string): HTMLElement {
    const element = this.#query(region)
    if (!element) throw new Error(`Joinery harness: no ${region} in ${this}`)
    return element
  }

  /** Its `@layout`: `default` (the header over the sidebar) or `alt` (the sidebar full height). */
  get layout(): string | null {
    return this.element.getAttribute('data-layout')
  }

  /** Whether it fills the window and only its content scrolls. */
  get isFullscreen(): boolean {
    return this.element.hasAttribute('data-fullscreen')
  }

  /** The header. Throws when it has none. */
  get header(): HTMLElement {
    return this.#region('header')
  }

  /** The sidebar region. Throws when it has none. */
  get sidebar(): HTMLElement {
    return this.#region('sidebar')
  }

  /** The content, a `<main>`. Throws when it has none. */
  get main(): HTMLElement {
    return this.#region('main')
  }

  /** The aside. Throws when it has none. */
  get aside(): HTMLElement {
    return this.#region('aside')
  }

  /** The footer. Throws when it has none. */
  get footer(): HTMLElement {
    return this.#region('footer')
  }

  /** Whether it has the region: `header`, `sidebar`, `main`, `aside` or `footer`. */
  has(region: 'header' | 'sidebar' | 'main' | 'aside' | 'footer'): boolean {
    return this.#query(region) !== null
  }

  /** The skip link. Throws when it has none. */
  get skipLink(): HTMLAnchorElement {
    return this.#region('skip-link') as HTMLAnchorElement
  }

  /** The skip link's text, or `''` when the shell has none. */
  get skipLinkLabel(): string {
    return text(this.#query('skip-link'))
  }

  /** Whether focus is on the content, as after the skip link. */
  get mainHasFocus(): boolean {
    return this.element.ownerDocument.activeElement === this.#query('main')
  }

  /** Follows the skip link, which moves focus to the content. */
  async skipToMain(): Promise<void> {
    await click(this.#region('skip-link'))
  }
}
