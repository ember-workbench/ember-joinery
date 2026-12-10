import { ChartHarness } from '@ember-joinery/chart/test-support'

/** The donut, with the two lines of text in its hole. */
export class DonutChartHarness extends ChartHarness {
  /** The total, the first line. */
  get centerTotal(): SVGTSpanElement | null {
    return this.seriesFor('visitors').element.querySelectorAll('tspan')[0] ?? null
  }

  /** The caption, the second line. */
  get centerCaption(): SVGTSpanElement | null {
    return this.seriesFor('visitors').element.querySelectorAll('tspan')[1] ?? null
  }
}
