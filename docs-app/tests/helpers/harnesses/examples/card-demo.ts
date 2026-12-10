import { ButtonHarness, CardHarness, InputHarness, child } from '@ember-joinery/test-support'

/** The login card: a page object, with its fields and buttons declared. */
export class LoginCard extends CardHarness {
  @child(ButtonHarness, { index: 0 }) declare signUp: ButtonHarness
  @child(InputHarness, { index: 0 }) declare email: InputHarness
  @child(InputHarness, { index: 1 }) declare password: InputHarness
  @child(ButtonHarness, { index: 1 }) declare login: ButtonHarness
  @child(ButtonHarness, { index: 2 }) declare google: ButtonHarness

  /** The "Forgot your password?" link. */
  get forgot(): HTMLAnchorElement {
    return this.content.querySelector('a')!
  }

  /** Whether the sign up button is in the header's action. */
  get signUpIsAction(): boolean {
    return this.action.contains(this.signUp.element)
  }

  /** The inner width of the footer, in pixels. */
  get footerWidth(): number {
    return this.footer.clientWidth
  }

  /** The layout width of a button, in whole pixels. */
  widthOf(button: ButtonHarness): number {
    return button.element.offsetWidth
  }
}
