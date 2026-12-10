import { PolarChartHarness } from '@ember-joinery/chart/test-support'

/** The radar chart, with the first label of its radius axis. */
export class RadarChartHarness extends PolarChartHarness {
  get firstRadiusTick(): SVGTextElement | null {
    return this.radiusAxis?.querySelector('text') ?? null
  }
}
