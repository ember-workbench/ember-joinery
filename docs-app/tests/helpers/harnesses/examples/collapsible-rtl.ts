import { CollapsibleHarness } from '@ember-joinery/test-support'

/** The order collapsible, with its title. */
export class Order extends CollapsibleHarness {
  get heading(): HTMLHeadingElement | null {
    return this.element.querySelector('h4')
  }
}
