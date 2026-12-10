import { AspectRatioHarness } from '@ember-joinery/test-support'

/** The photo, with the figure around it and its caption. */
export class FigurePhoto extends AspectRatioHarness {
  get figure(): HTMLElement {
    return this.element.closest('figure')!
  }

  get caption(): HTMLElement {
    return this.figure.querySelector('figcaption')!
  }
}
