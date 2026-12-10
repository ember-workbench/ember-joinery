import { ButtonHarness } from '@ember-joinery/test-support'

/** The ghost button that holds the collapsed crumbs. */
export class EllipsisButton extends ButtonHarness {
  /** The ellipsis inside the button. */
  get ellipsis(): HTMLElement | null {
    return this.element.querySelector('[data-slot="breadcrumb-ellipsis"]')
  }

  /** The hidden text that names the button. */
  get hiddenName(): HTMLElement | null {
    return this.element.querySelector('.sr-only')
  }
}
