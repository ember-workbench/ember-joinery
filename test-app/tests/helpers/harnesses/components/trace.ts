import { TraceCollapsibleHarness, TraceLineHarness } from '@ember-joinery/test-support'

/** A line, with the svg of its first icon. */
export class Line extends TraceLineHarness {
  /** The svg in the first icon of the line, or `null`. */
  get iconSvg(): SVGSVGElement | null {
    return this.icons[0]?.querySelector('svg') ?? null
  }
}

/** A collapsible row, with the parts of its content and its chevron. */
export class Row extends TraceCollapsibleHarness {
  /** The inner box of the content, which draws the indent. */
  get inner(): HTMLElement | null {
    return this.content.querySelector('[data-slot="trace-collapsible-content-inner"]')
  }

  /** The svg of the chevron in the indicator. */
  get chevron(): SVGSVGElement | null {
    return this.indicator.querySelector('svg')
  }

  /** How many paths the chevron's svg has: it shows which icon it is. */
  get chevronPaths(): number {
    return this.indicator.querySelectorAll('svg path').length
  }
}
