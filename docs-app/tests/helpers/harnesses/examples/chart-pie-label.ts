import { ChartHarness } from '@ember-joinery/chart/test-support'

/** The pie chart, with the text of its labels. */
export class LabelledPie extends ChartHarness {
  /** The text of each label outside the pie. */
  get labelTexts(): Element[] {
    return [...this.surface.querySelectorAll('.recharts-pie-label-text')]
  }
}
