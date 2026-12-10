import { IconHarness } from '@ember-joinery/test-support'
import { CarouselHarness as BaseCarouselHarness } from '@ember-joinery/carousel/test-support'

/** An icon, with the `d` of each path it draws. */
export class DrawnIcon extends IconHarness {
  /** The `d` of each path, in order. */
  get paths(): (string | null)[] {
    return [...this.element.querySelectorAll('path')].map(path => path.getAttribute('d'))
  }
}

/** A carousel, with what the test's own slides hold. */
export class CarouselHarness extends BaseCarouselHarness {
  /** The link in the slide at `index`. */
  linkIn(index: number): HTMLAnchorElement {
    return this.slides[index]!.querySelector('a')!
  }

  /** The caption field in the slide at `index`. */
  captionIn(index: number): HTMLInputElement {
    return this.slides[index]!.querySelector('input')!
  }
}
