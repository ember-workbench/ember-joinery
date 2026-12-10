import { PolarChartHarness } from '@ember-joinery/chart/test-support'

/** A radial chart, with the label and axis elements these tests read. */
export class RadialChartHarness extends PolarChartHarness {
  /** The bars' labels, in order. */
  get barLabels(): SVGTextElement[] {
    return [...this.surface.querySelectorAll<SVGTextElement>('[data-test-jn-part="label"]')]
  }

  /** The arc a label runs along. */
  arcOf(label: Element): SVGPathElement | null {
    return label.querySelector('defs path')
  }

  /** The text path of a label. */
  textPathOf(label: Element): SVGTextPathElement | null {
    return label.querySelector('textPath')
  }

  /** The element the radius axis's Label renders, which has `data-total`. */
  get total(): SVGElement | null {
    return this.radiusAxis?.querySelector('[data-total]') ?? null
  }

  /** The radius axis's line. */
  get radiusAxisLine(): SVGLineElement | null {
    return this.radiusAxis?.querySelector('line') ?? null
  }
}
