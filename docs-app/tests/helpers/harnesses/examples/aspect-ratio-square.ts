import { AspectRatioHarness } from '@ember-joinery/test-support'

/** The aspect ratio, with the photo inside it. */
export class PhotoFrame extends AspectRatioHarness {
  get image(): HTMLImageElement | null {
    return this.element.querySelector('img')
  }
}
