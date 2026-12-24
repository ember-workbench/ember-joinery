import { ChartLegendHarness } from '@ember-joinery/chart/test-support'

/** The legend, with the icon that a declaration with an `@icon` puts in it. */
export class LegendHarness extends ChartLegendHarness {
  /** The first svg in the legend, or `null` when there is none. */
  get icon(): SVGSVGElement | null {
    return this.element.querySelector('svg')
  }
}
