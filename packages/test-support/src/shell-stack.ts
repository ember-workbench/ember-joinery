import { click } from '@ember/test-helpers'
import { Harness } from './harness.ts'
import { accessibleName, textOf } from './-private/checkable.ts'
import { motionEnd } from './-private/motion.ts'

/**
 * A page of a `<ShellStack>` from `@ember-joinery/ember`: `<ShellPage>`. Find it by its `@name`,
 * or take it from `ShellStackHarness.pages`.
 *
 *   const post = new ShellPageHarness('post')
 *   assert.strictEqual(post.title, 'Pilot Coffee')
 *   assert.strictEqual(post.backLabel, 'Back to Posts')
 *   await post.back()
 */
export class ShellPageHarness extends Harness {
  static override component = 'shell-page'

  /** Its heading, which gets focus when the page is pushed. */
  get heading(): HTMLElement {
    return this.element.querySelector<HTMLElement>('[data-jn-shell-page-title]')!
  }

  /** Its title: the text of its heading. */
  get title(): string {
    return textOf(this.heading)
  }

  /** Its Back control over the title, or `null` for the root page. */
  get backControl(): HTMLElement | null {
    return this.element.querySelector<HTMLElement>('[data-jn-shell-page-back]')
  }

  /** The accessible name of its Back control (`Back to` and the page before), or `''`. */
  get backLabel(): string {
    const control = this.backControl
    return control ? accessibleName(control) : ''
  }

  /** The title of the page before, as its Back control shows it, or `''` for the root. */
  get previousTitle(): string {
    const control = this.backControl
    return control ? textOf(control) : ''
  }

  /** Whether another page covers it: it is inert, and it does not show when that page is in place. */
  get isCovered(): boolean {
    return this.element.inert
  }

  /** Whether it shows (`visibility`). A covered page shows until the page over it is in place. */
  get isVisible(): boolean {
    return getComputedStyle(this.element).visibility === 'visible'
  }

  /** How far it is scrolled. */
  get scrollTop(): number {
    return this.element.scrollTop
  }

  /** Whether focus is on its heading. */
  get hasHeadingFocus(): boolean {
    return this.element.ownerDocument.activeElement === this.heading
  }

  /** Scrolls it to `top`. */
  scrollTo(top: number): void {
    this.element.scrollTop = top
    this.element.dispatchEvent(new Event('scroll'))
  }

  /** Presses its Back control. Throws on the root page. */
  async back(): Promise<void> {
    const control = this.backControl
    if (!control) throw new Error(`Joinery harness: no Back control in ${this}`)
    await click(control)
  }

  /** Waits until it is in its place: a pushed page moves in from the side. */
  async moved(): Promise<void> {
    await motionEnd(this.element)
  }
}

/**
 * Drives a `<ShellStack>` from `@ember-joinery/ember`: the drill-down stack of a section of the
 * app shell. It reads the pages and goes back.
 *
 *   const stack = new ShellStackHarness('posts') // <ShellStack @name="posts">
 *   assert.deepEqual(stack.titles, ['Posts', 'Pilot Coffee'])
 *   assert.strictEqual(stack.depth, 1)
 *   await stack.back()
 *
 * The Back control of the rail is on `ShellToolbarHarness` (`backControl`, `back()`).
 */
export class ShellStackHarness extends Harness {
  static override component = 'shell-stack'

  /** How many pages are over the first one: 0 at the root. */
  get depth(): number {
    return Number(this.element.getAttribute('data-depth'))
  }

  /** Whether it is the stack that shows (`@active`). */
  get isActive(): boolean {
    return this.element.hasAttribute('data-active')
  }

  /** Its pages, the root first and the top one last. A page that moves out is not one. */
  get pages(): ShellPageHarness[] {
    return this.findAll(ShellPageHarness)
  }

  /** The title of each page, the root first. */
  get titles(): string[] {
    return this.pages.map(page => page.title)
  }

  /** The page on top. Throws when it has no page. */
  get top(): ShellPageHarness {
    const pages = this.pages
    const top = pages.at(-1)
    if (!top) throw new Error(`Joinery harness: no page in ${this}`)
    return top
  }

  /** The page that moves out after a pop, or `null`. It stays for the time of its motion. */
  get leaving(): HTMLElement | null {
    return this.element.querySelector<HTMLElement>(
      ':scope > [data-jn-shell-page][data-state="closed"]',
    )
  }

  /** Waits until each page is in its place, and each covered page is hidden. */
  async moved(): Promise<void> {
    await motionEnd(this.element)
  }

  /** Goes back one page, with the Back control of the page on top. */
  async back(): Promise<void> {
    await this.top.back()
  }
}
