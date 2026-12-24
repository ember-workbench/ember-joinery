import { PolarChartHarness } from '@ember-joinery/chart/test-support'

/** A radar chart, with the parts of its axes that the harness does not give. */
export class Radar extends PolarChartHarness {
  /** The `<text>` labels of the angle axis. */
  get angleTexts(): SVGTextElement[] {
    return [...(this.angleAxis?.querySelectorAll('text') ?? [])]
  }

  /** The line of the angle axis. */
  get angleAxisLine(): SVGPathElement | null {
    return this.angleAxis?.querySelector('.recharts-polar-angle-axis-line') ?? null
  }

  /** The `<text>` labels of the radius axis. */
  get radiusTexts(): SVGTextElement[] {
    return [...(this.radiusAxis?.querySelectorAll('text') ?? [])]
  }

  /** The line of the radius axis, or `null` when it is not drawn. */
  get radiusAxisLine(): SVGPathElement | null {
    return this.radiusAxis?.querySelector('.recharts-polar-radius-axis-line') ?? null
  }

  /** The wrapper recharts puts around the legend. */
  get legendWrapper(): HTMLElement | null {
    return this.wrapper.querySelector('.recharts-legend-wrapper')
  }

  /** The `<title>` of the chart's surface. */
  get surfaceTitle(): Element | null {
    return this.surface.querySelector('title')
  }

  /** The `<tspan>` of a tick label. */
  tspanOf(text: Element): SVGTSpanElement {
    return text.querySelector('tspan')!
  }
}
