import { PolarChartHarness } from '@ember-joinery/chart/test-support'

/** The radial chart, with its first bar label and the path that label runs along. */
export class LabelledRadial extends PolarChartHarness {
  get firstLabel(): SVGElement {
    return this.surface.querySelector('[data-test-jn-part="label"]')!
  }

  get firstLabelPath(): SVGTextPathElement | null {
    return this.firstLabel.querySelector('textPath')
  }
}
