import { CollapsibleHarness } from '@ember-joinery/test-support'

/** The details collapsible, with the chevron in its trigger and the widths to compare. */
export class ProductDetails extends CollapsibleHarness {
  get chevron(): SVGSVGElement {
    return this.trigger.querySelector('svg')!
  }

  get triggerWidth(): number {
    return this.trigger.offsetWidth
  }

  get innerWidth(): number {
    return this.element.clientWidth
  }
}
