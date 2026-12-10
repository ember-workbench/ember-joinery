import { EmptyHarness } from '@ember-joinery/test-support'

/** The empty-state harness, with the parts these tests read as elements. */
export class EmptyState extends EmptyHarness {
  /** Its title part. */
  get titlePart(): HTMLElement {
    return this.part('title')
  }

  /** Its first description part. */
  get descriptionPart(): HTMLElement {
    return this.part('description')
  }

  /** The `<svg>` in its media part. */
  get mediaSvg(): SVGSVGElement | null {
    return this.media.querySelector('svg')
  }

  /** The link in its first description. */
  get descriptionLink(): HTMLAnchorElement | null {
    return this.descriptionPart.querySelector('a')
  }
}
