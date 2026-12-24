import { ChartHarness } from '@ember-joinery/chart/test-support'

/** The chart harness, with the elements of recharts that it has no getter for. */
export class Chart extends ChartHarness {
  /** The first tick label of an axis. */
  tickLabel(axis: 'xAxis' | 'yAxis'): SVGTextElement {
    return this.surface.querySelector<SVGTextElement>(`.recharts-${axis}-tick-labels text`)!
  }

  /** The `<tspan>` inside a label's `<text>`. */
  tspanOf(text: Element): SVGTSpanElement | null {
    return text.querySelector('tspan')
  }

  /** Each `<text>` of the label lists, in the order recharts draws them. */
  get labelTexts(): SVGTextElement[] {
    return [...this.surface.querySelectorAll<SVGTextElement>('.recharts-label-list text')]
  }

  /** The text of the `<style>` that the container writes. */
  get styleText(): string {
    return this.element.querySelector('style')!.textContent!
  }

  /** recharts' box around the legend. */
  get legendWrapper(): HTMLElement {
    return this.wrapper.querySelector<HTMLElement>('.recharts-legend-wrapper')!
  }

  /** recharts' box around the tooltip. */
  get tooltipWrapper(): HTMLElement {
    return this.wrapper.querySelector<HTMLElement>('.recharts-tooltip-wrapper')!
  }

  /** The icon in the legend. */
  get legendIcon(): SVGSVGElement | null {
    return this.legend!.element.querySelector('svg')
  }

  /** The icon in the tooltip. */
  get tooltipIcon(): SVGSVGElement | null {
    return this.tooltip!.element.querySelector('svg')
  }

  /** The kcal entry that a test's own formatter draws in the tooltip for a series. */
  kcalOf(name: string): Element | null {
    return this.tooltip!.element.querySelector(`[data-test-kcal="${name}"]`)
  }

  /** The totals that a test's own formatter draws in the tooltip. */
  get totals(): Element[] {
    return [...this.tooltip!.element.querySelectorAll('[data-test-total]')]
  }

  /** The entry that a test's own class formatter draws in the tooltip. */
  get labelledEntry(): Element | null {
    return this.tooltip!.element.querySelector('[data-test-labelled]')
  }
}
