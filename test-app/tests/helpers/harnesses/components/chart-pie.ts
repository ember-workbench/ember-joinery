import { ChartHarness } from '@ember-joinery/chart/test-support'

/** A pie chart, with the SVG parts that the chart harness does not name. */
export class PieChartHarness extends ChartHarness {
  /** The text of each label drawn past the sectors. */
  get labelTexts(): Element[] {
    return [...this.surface.querySelectorAll('.recharts-pie-label-text')]
  }

  /** Each label that `VisitorsLabel` draws. */
  get customLabels(): Element[] {
    return [...this.element.querySelectorAll('[data-test-custom-label]')]
  }

  /** Each text of the label list. */
  get labelListTexts(): Element[] {
    return [...this.surface.querySelectorAll('.recharts-label-list text')]
  }

  /** The first `<tspan>` in `element`. */
  tspanOf(element: Element): Element | null {
    return element.querySelector('tspan')
  }

  /** The box that holds the tooltip. */
  get tooltipBox(): HTMLElement {
    return this.wrapper.querySelector<HTMLElement>('.recharts-tooltip-wrapper')!
  }

  /** The box that holds the legend. */
  get legendBox(): HTMLElement {
    return this.wrapper.querySelector<HTMLElement>('.recharts-legend-wrapper')!
  }

  /** The total that `Total` draws in the hole. */
  get total(): Element | null {
    return this.element.querySelector('[data-test-total]')
  }

  /** The value that `VisitorsValue` draws. */
  get drawnValue(): Element | null {
    return this.surface.querySelector('[data-test-visitors]')
  }

  /** The text of a Label with `@class="fill-foreground"`. */
  get centreText(): Element | null {
    return this.surface.querySelector('text.fill-foreground')
  }
}
