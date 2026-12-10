import { ButtonHarness, PageHarness, child } from '@ember-joinery/test-support'

/** The contacts page: a page object, with its buttons declared. */
export class ContactsPage extends PageHarness {
  @child(ButtonHarness, { index: 0 }) declare back: ButtonHarness
  @child(ButtonHarness, { index: 1 }) declare add: ButtonHarness

  /** The contacts: the list items in the body. */
  get contacts(): HTMLElement[] {
    return [...this.body.querySelectorAll<HTMLElement>('li')]
  }
}
