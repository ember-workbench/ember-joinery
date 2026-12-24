import { PaginationHarness } from '@ember-joinery/test-support'

/** The pagination, with the arrow of its previous link. */
export class Pagination extends PaginationHarness {
  get previousArrow(): SVGElement | null {
    return this.previous.querySelector('svg')
  }
}
