import { ItemHarness } from '@ember-joinery/test-support'

/** A model, with the image in its header. */
export class ModelItem extends ItemHarness {
  get image(): HTMLImageElement {
    return this.header.querySelector('img')!
  }

  /** The image's offset sizes, which the test container's scale() leaves alone. */
  get imageSize(): [number, number] {
    return [this.image.offsetWidth, this.image.offsetHeight]
  }
}
