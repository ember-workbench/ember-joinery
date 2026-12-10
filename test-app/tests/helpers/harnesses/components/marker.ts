import { MarkerHarness } from '@ember-joinery/test-support'

/** The marker harness, with the icon in its icon part. */
export class Mark extends MarkerHarness {
  /** The `<svg>` in its icon part. */
  get iconSvg(): SVGSVGElement | null {
    return this.icon.querySelector('svg')
  }
}
