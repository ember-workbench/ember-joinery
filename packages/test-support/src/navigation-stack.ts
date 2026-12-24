import { click } from '@ember/test-helpers'
import { Harness } from './harness.ts'
import { sendPointer } from './send-pointer.ts'

/**
 * Drives a `<NavigationStack>` from `@ember-joinery/ember`: reads its depth and direction, and
 * goes back with its back button or with an edge swipe.
 *
 *   const stack = new NavigationStackHarness('contacts') // <NavigationStack @name="contacts">
 *   assert.strictEqual(stack.depth, 1)
 *   await stack.back()
 *   assert.strictEqual(stack.direction, 'pop')
 *
 * The stack wraps the app's screens, so the parts inside it still belong to the components
 * around them. A page object can extend this class and declare the screens' components with
 * `@child`.
 */
export class NavigationStackHarness extends Harness {
  static override component = 'navigation-stack'

  /** How many screens are below the current screen: 0 on the first screen. */
  get depth(): number {
    return Number(this.element.getAttribute('data-depth'))
  }

  /** Whether there is a screen to go back to. */
  get canGoBack(): boolean {
    return this.depth > 0
  }

  /** Which way the last change of depth went: `push` or `pop`. */
  get direction(): string | null {
    return this.element.getAttribute('data-direction')
  }

  /** Whether a swipe from the inline-start edge goes back (`data-edge-swipe`). */
  get isEdgeSwipeActive(): boolean {
    return this.element.hasAttribute('data-edge-swipe')
  }

  /** The element that holds the screens, which a view transition slides. */
  get content(): HTMLElement {
    return this.element.querySelector<HTMLElement>(':scope > [data-jn-navigation-stack-content]')!
  }

  /** Its own back button, or `null` when the stack shows none: not one of a stack inside it. */
  get backButton(): HTMLElement | null {
    const root = this.element
    return (
      [...root.querySelectorAll<HTMLElement>('[data-jn-navigation-stack-back]')].find(
        button => button.closest('[data-jn-navigation-stack]') === root,
      ) ?? null
    )
  }

  /** The back button's text, or `''` without one. */
  get backLabel(): string {
    return (this.backButton?.textContent ?? '').replace(/\s+/g, ' ').trim()
  }

  /** Clicks the back button. Throws when the stack shows none. */
  async back(): Promise<void> {
    const button = this.backButton
    if (!button) throw new Error(`Joinery harness: no back button in ${this}`)
    await click(button)
  }

  /** Swipes with a touch from the inline-start edge, 120px toward the inline end. */
  async swipeBack(): Promise<void> {
    const root = this.element
    const { left, right, top } = root.getBoundingClientRect()
    const rtl = getComputedStyle(root).direction === 'rtl'
    const from = rtl ? right - 5 : left + 5
    const to = rtl ? from - 120 : from + 120
    const init = { pointerType: 'touch', clientY: top + 5 }
    await sendPointer(root, 'pointerdown', { ...init, clientX: from })
    await sendPointer(root, 'pointermove', { ...init, clientX: to })
    await sendPointer(root, 'pointerup', { ...init, clientX: to, buttons: 0 })
  }
}
