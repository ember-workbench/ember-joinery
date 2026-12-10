import {
  ButtonHarness,
  CardHarness,
  FieldHarness,
  InputHarness,
  child,
} from '@ember-joinery/test-support'

/** The login card, as a page object: its fields, its buttons and its links. */
export class LoginCard extends CardHarness {
  @child(FieldHarness, { index: 0 }) declare emailField: FieldHarness
  @child(FieldHarness, { index: 1 }) declare passwordField: FieldHarness
  @child(FieldHarness, { index: 2 }) declare actions: FieldHarness
  @child(InputHarness, { index: 0 }) declare email: InputHarness
  @child(InputHarness, { index: 1 }) declare password: InputHarness
  @child(ButtonHarness, { index: 0 }) declare login: ButtonHarness
  @child(ButtonHarness, { index: 1 }) declare google: ButtonHarness

  get form(): HTMLFormElement {
    return this.element.querySelector('form')!
  }

  /** Whether the form would submit now. */
  get isValid(): boolean {
    return this.form.checkValidity()
  }

  /** The "Forgot your password?" link, and the label row it sits in. */
  get forgot(): HTMLAnchorElement {
    return this.link('Forgot your password?')
  }

  get forgotRow(): HTMLElement {
    return this.forgot.parentElement!
  }

  /** The page around the card. */
  get page(): HTMLElement {
    return this.element.closest<HTMLElement>('.min-h-svh')!
  }

  /** The card's width as layout gives it, which the test container's scale() leaves alone. */
  get width(): number {
    return this.element.offsetWidth
  }

  /** A link in the card, by its text. */
  link(text: string): HTMLAnchorElement {
    const found = [...this.element.querySelectorAll('a')].find(a => a.textContent?.trim() === text)
    if (!found) throw new Error(`No link "${text}" in the login card`)
    return found
  }
}
