import { click } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

const text = (element: Element | null | undefined): string =>
  (element?.textContent ?? '').replace(/\s+/g, ' ').trim()

/** An element of this component, also inside a nested Joinery component (a Button, a Card). */
function own<E extends Element = HTMLElement>(root: Element, part: string): E | null {
  return root.querySelector<E>(`[data-test-jn-part="${part}"]`)
}

function required(root: Element, part: string): HTMLElement {
  const element = own(root, part)
  if (!element) throw new Error(`Joinery auth harness: no "${part}" part`)
  return element
}

/**
 * Drives an `<AuthCallback>` from `@ember-joinery/auth`:
 *
 *   const callback = new AuthCallbackHarness()
 *   assert.strictEqual(callback.reason, 'Auth0 said: “access_denied: …”.')
 */
export class AuthCallbackHarness extends Harness {
  static override component = 'auth-callback'

  /** Whether "Signing you in" shows. */
  get isWorking(): boolean {
    return own(this.element, 'working') !== null
  }

  /** The text that says why the sign-in did not complete, or `''`. */
  get reason(): string {
    return text(own(this.element, 'reason'))
  }

  /** Clicks Try again. */
  async tryAgain(): Promise<void> {
    await click(required(this.element, 'try-again'))
  }
}
