import { SpinnerHarness } from '@ember-joinery/test-support'

/** The spinner, with the strokes of its icon. */
export class StrokedSpinner extends SpinnerHarness {
  get paths(): SVGPathElement[] {
    return [...this.element.querySelectorAll('path')]
  }
}
