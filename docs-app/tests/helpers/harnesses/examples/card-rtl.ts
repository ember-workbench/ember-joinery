import { ButtonHarness, CardHarness, InputHarness, child } from '@ember-joinery/test-support'

/** The login card, in Arabic: a page object, with its fields and buttons declared. */
export class LoginCard extends CardHarness {
  @child(ButtonHarness, { index: 0 }) declare signUp: ButtonHarness
  @child(InputHarness, { index: 0 }) declare email: InputHarness
  @child(InputHarness, { index: 1 }) declare password: InputHarness
  @child(ButtonHarness, { index: 1 }) declare login: ButtonHarness

  /** The "Forgot your password?" link. */
  get forgot(): HTMLAnchorElement {
    return this.content.querySelector('a')!
  }
}
