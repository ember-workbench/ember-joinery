import { ChartHarness } from '@ember-joinery/chart/test-support'

/** The chart, with the first label that its label lists draw. */
export class LabelledChart extends ChartHarness {
  /** The first label of the first label list: January's month. */
  get firstLabel(): SVGTextElement {
    return this.surface.querySelector<SVGTextElement>('.recharts-label-list text')!
  }
}
