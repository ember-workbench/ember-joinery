import { ChartHarness } from '@ember-joinery/chart/test-support'

/** The chart, with the gradients it defines. */
export class GradientChart extends ChartHarness {
  /** The gradient with this id, in the chart's SVG. */
  gradient(id: string): Element | null {
    return this.surface.querySelector(`#${id}`)
  }
}
