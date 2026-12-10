import { Harness } from '@ember-joinery/test-support'

/** The example, in a root of the test's own: where the portal is, and the named target. */
export class StargateHarness extends Harness {
  static override component = 'portal-stargate'

  /** The fieldset the `<Portal>` is in. */
  get origin(): HTMLFieldSetElement {
    return this.element.querySelector('fieldset')!
  }

  /** The `<PortalTarget>`, rendered after the fieldset. */
  get target(): Element | null {
    return this.origin.nextElementSibling
  }
}
