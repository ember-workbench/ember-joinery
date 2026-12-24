import { BreadcrumbHarness } from '@ember-joinery/test-support'

/** A breadcrumb, with the icon of its first separator. */
export class Breadcrumb extends BreadcrumbHarness {
  get firstChevron(): SVGElement | null {
    return this.separators[0]!.querySelector('svg')
  }
}
