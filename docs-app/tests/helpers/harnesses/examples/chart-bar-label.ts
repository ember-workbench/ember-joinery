import { ChartHarness } from '@ember-joinery/chart/test-support'

/** A bar chart, with the text of its first label. */
export class BarChart extends ChartHarness {
  get firstLabel(): SVGTextElement | null {
    return this.surface.querySelector('.recharts-label-list text')
  }
}
