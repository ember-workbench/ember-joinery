import { ScrollAreaHarness } from '@ember-joinery/test-support'

/** The scroll area, with the photos in its viewport. */
export class PhotoRow extends ScrollAreaHarness {
  /** Each photo's figure. */
  get figures(): HTMLElement[] {
    return [...this.viewport.querySelectorAll('figure')]
  }

  /** The first photo. */
  get image(): HTMLElement | null {
    return this.viewport.querySelector('img')
  }

  /** The first photo's caption. */
  get caption(): HTMLElement | null {
    return this.viewport.querySelector('figcaption')
  }
}
