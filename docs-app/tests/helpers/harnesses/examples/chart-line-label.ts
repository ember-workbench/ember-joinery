import { ChartHarness } from '@ember-joinery/chart/test-support'

/** The chart, with the first label of its label list. */
export class LabelledChart extends ChartHarness {
  get firstLabel(): SVGTextElement {
    return this.surface.querySelector('.recharts-label-list text')!
  }
}
