import { IconHarness } from '@ember-joinery/test-support'

/** A separator's icon, with the circle that lucide's dot draws. */
export class DotIcon extends IconHarness {
  get circle(): SVGCircleElement | null {
    return this.element.querySelector('circle')
  }
}
