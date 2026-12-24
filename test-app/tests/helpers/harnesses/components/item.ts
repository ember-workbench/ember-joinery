import { ItemHarness } from '@ember-joinery/test-support'

/** An item, with what its media holds. */
export class MediaItem extends ItemHarness {
  /** The `<img>` in its media. */
  get image(): HTMLElement {
    return this.media.querySelector('img')!
  }

  /** The `<svg>` icon in its media. */
  get icon(): SVGElement {
    return this.media.querySelector('svg')!
  }
}
