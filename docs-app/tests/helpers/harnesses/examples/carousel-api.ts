import { CarouselHarness } from '@ember-joinery/carousel/test-support'

/** The carousel, with the count line that the example shows under it. */
export class CountedCarousel extends CarouselHarness {
  get count(): HTMLElement {
    return this.element.parentElement!.querySelector(':scope > .text-muted-foreground')!
  }
}
