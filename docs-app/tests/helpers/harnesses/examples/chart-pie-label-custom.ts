import { ChartHarness } from '@ember-joinery/chart/test-support'

/** A pie chart, with the text of its first label. */
export class PieChart extends ChartHarness {
  get firstLabel(): SVGTextElement | null {
    return this.surface.querySelector('.recharts-pie-labels text')
  }
}
