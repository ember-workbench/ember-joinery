import { RatingHarness } from '@ember-joinery/test-support'

/** The rating, with the icons that the example's Star component draws. */
export class StarRating extends RatingHarness {
  /** The icon in each item. */
  get icons(): Element[] {
    return [...this.element.querySelectorAll('.item > .icon')]
  }
}
