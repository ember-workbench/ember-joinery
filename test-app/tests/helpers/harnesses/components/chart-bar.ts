import { ChartHarness } from '@ember-joinery/chart/test-support'

/** The chart harness, with the label elements that recharts draws. */
export class Chart extends ChartHarness {
  /** Each `<text>` of the label lists, in the order recharts draws them. */
  get labelTexts(): SVGTextElement[] {
    return [...this.surface.querySelectorAll<SVGTextElement>('.recharts-label-list text')]
  }

  /** The `<tspan>` inside a label's `<text>`. */
  tspanOf(text: Element): SVGTSpanElement | null {
    return text.querySelector('tspan')
  }
}
