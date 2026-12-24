import { Harness } from '@ember-joinery/test-support'

/** The example, in a root of the test's own: where the portal is, and the element it renders in. */
export class PortalElementHarness extends Harness {
  static override component = 'portal-element'

  /** The fieldset the `<Portal>` is in. */
  get origin(): HTMLFieldSetElement {
    return this.element.querySelector('fieldset')!
  }

  /** The element the example creates, rendered after the fieldset. */
  get target(): Element | null {
    return this.origin.nextElementSibling
  }
}
