import { RatingHarness } from '@ember-joinery/test-support'

/** The rating, with the icon and the label of each item. */
export class RatingWithIcons extends RatingHarness {
  /** The icon of the item worth `value`. */
  iconOf(value: number): SVGElement {
    return this.item(value).querySelector<SVGElement>('.jn-rating-icon')!
  }

  /** The `<label>` of the item worth `value`. */
  labelElement(value: number): HTMLLabelElement {
    return this.item(value).querySelector('label')!
  }
}
