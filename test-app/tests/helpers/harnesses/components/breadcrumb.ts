import { BreadcrumbHarness } from '@ember-joinery/test-support'

/** The breadcrumb, with the icons inside its parts. */
export class Breadcrumbs extends BreadcrumbHarness {
  /** The first icon (`svg`) inside `element`, or `null`. */
  iconIn(element: Element): SVGSVGElement | null {
    return element.getElementsByTagName('svg')[0] ?? null
  }

  /** How many icons (`svg`) `element` holds. */
  iconCountIn(element: Element): number {
    return element.getElementsByTagName('svg').length
  }

  /** The first `path` of the icon inside `element`, or `null`. */
  pathIn(element: Element): SVGPathElement | null {
    return element.getElementsByTagName('path')[0] ?? null
  }

  /** The text of the ellipsis that only a screen reader reads. */
  get ellipsisLabel(): Element | null {
    return this.part('ellipsis').querySelector('[data-slot="visually-hidden"]')
  }
}
