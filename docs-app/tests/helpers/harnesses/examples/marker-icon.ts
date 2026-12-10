import { MarkerHarness } from '@ember-joinery/test-support'

/** A marker, with the svg in its icon. */
export class IconMarker extends MarkerHarness {
  get svg(): SVGElement {
    return this.icon.querySelector('svg')!
  }
}
