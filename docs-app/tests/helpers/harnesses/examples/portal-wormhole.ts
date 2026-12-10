import { Harness } from '@ember-joinery/test-support'

/** The example, in a root of the test's own: where the portals are, and the element they find. */
export class WormholeHarness extends Harness {
  static override component = 'portal-wormhole'

  /** The fieldset the two `<Portal>`s are in. */
  get origin(): HTMLFieldSetElement {
    return this.element.querySelector('fieldset')!
  }

  /** The element whose id they name, rendered after them. */
  get target(): HTMLElement {
    return this.element.querySelector('#wormhole-target')!
  }
}
