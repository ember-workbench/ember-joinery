import { AttachmentHarness } from '@ember-joinery/test-support'

/** An attachment, with the icon that its media shows. */
export class IconAttachmentHarness extends AttachmentHarness {
  /** The `<svg>` icon in its media. */
  get mediaIcon(): SVGElement {
    return this.media.querySelector('svg')!
  }
}
