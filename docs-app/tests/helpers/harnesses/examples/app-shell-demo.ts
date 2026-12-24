import { AppShellHarness, ButtonHarness, child } from '@ember-joinery/test-support'

/** The shop's shell: a page object, with its button, its current link and its heading. */
export class Shop extends AppShellHarness {
  @child(ButtonHarness) declare notifications: ButtonHarness

  /** The link in the sidebar that has `aria-current="page"`. */
  get currentLink(): HTMLElement | null {
    return this.sidebar.querySelector('[aria-current="page"]')
  }

  /** The heading of the content. */
  get heading(): HTMLElement | null {
    return this.main.querySelector('h1')
  }
}
