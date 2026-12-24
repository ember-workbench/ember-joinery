import { click, fillIn } from '@ember/test-helpers'
import { ButtonHarness, Harness } from '@ember-joinery/test-support'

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
 * Drives a `<SignInForm>` from `@ember-joinery/auth`:
 *
 *   const form = new SignInFormHarness()
 *   await form.signIn('joe', 'secret')
 *   assert.strictEqual(form.error, 'The user name or password is not correct.')
 */
export class SignInFormHarness extends Harness {
  static override component = 'sign-in-form'

  /** The card title. */
  get title(): string {
    return text(this.element.querySelector('[data-slot="card-title"]'))
  }

  /** The text under the title. */
  get description(): string {
    return text(this.element.querySelector('[data-slot="card-description"]'))
  }

  /** The title of the error alert, or `''` with no error. */
  get error(): string {
    return text(own(this.element, 'sign-in-error')?.querySelector('[data-slot="alert-title"]'))
  }

  /** The description of the error alert, or `''`. */
  get errorDescription(): string {
    return text(
      own(this.element, 'sign-in-error')?.querySelector('[data-slot="alert-description"]'),
    )
  }

  /** Whether it shows the password fields (a cookie adapter). */
  get hasPasswordFields(): boolean {
    return this.element.querySelector('input[name="password"]') !== null
  }

  /** Whether it shows the passkey button. */
  get hasPasskeyButton(): boolean {
    return own(this.element, 'passkey') !== null
  }

  /** Whether the "Waiting for your passkey" status shows. */
  get isWaitingForPasskey(): boolean {
    return own(this.element, 'passkey-status') !== null
  }

  /** The user name field. */
  get usernameInput(): HTMLInputElement {
    return this.element.querySelector('input[name="username"]') as HTMLInputElement
  }

  /** The password field. */
  get passwordInput(): HTMLInputElement {
    return this.element.querySelector('input[name="password"]') as HTMLInputElement
  }

  /** The `<SignInButton>` of a redirect adapter. */
  get signInButton(): ButtonHarness {
    return this.find(ButtonHarness, { name: 'sign-in' })
  }

  /** Fills the user name and the password, then submits. */
  async signIn(username: string, password: string): Promise<void> {
    await fillIn(this.usernameInput, username)
    await fillIn(this.passwordInput, password)
    await click(required(this.element, 'submit'))
  }

  /** Clicks "Sign in with a passkey", and waits until the sign-in ends. */
  async signInWithPasskey(): Promise<void> {
    await click(required(this.element, 'passkey'))
  }
}
