import { CollapsibleHarness } from '@ember-joinery/test-support'

/** A collapsible, with the chevron in its trigger. */
export class Collapsible extends CollapsibleHarness {
  get chevron(): SVGElement | null {
    return this.trigger.querySelector('svg')
  }
}
