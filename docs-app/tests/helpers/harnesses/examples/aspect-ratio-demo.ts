import { AspectRatioHarness } from '@ember-joinery/test-support'

/** The aspect ratio, with the photo in it. */
export class PhotoHarness extends AspectRatioHarness {
  get image(): HTMLImageElement | null {
    return this.element.querySelector('img')
  }
}
