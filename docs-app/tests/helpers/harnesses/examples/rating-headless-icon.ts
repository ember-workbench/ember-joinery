import { RatingHarness } from '@ember-joinery/test-support'

/** The rating, with the icons that turn over when picked. */
export class FlipRating extends RatingHarness {
  /** The icons turned over (`rotate-180`). */
  get flipped(): Element[] {
    return [...this.element.querySelectorAll('.rotate-180')]
  }

  /** The icon of the item `value`. */
  iconOf(value: number): Element {
    return this.item(value).querySelector('[aria-hidden="true"] > div')!
  }
}
