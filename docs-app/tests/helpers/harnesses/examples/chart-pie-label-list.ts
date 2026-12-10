import { ChartHarness } from '@ember-joinery/chart/test-support'

/** The pie, with the first label of its label list. */
export class LabelledPie extends ChartHarness {
  get firstLabel(): SVGTextElement {
    return this.surface.querySelector('.recharts-label-list text')!
  }
}
