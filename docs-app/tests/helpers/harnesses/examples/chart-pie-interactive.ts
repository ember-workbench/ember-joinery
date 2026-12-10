import { ChartHarness } from '@ember-joinery/chart/test-support'

/** The donut, with the text in its hole and the radius of each sector. */
export class DonutChart extends ChartHarness {
  /** Looked up each time: the pie is drawn anew when its Label's value changes. */
  get visitors(): (string | null)[] {
    return Array.from(
      this.seriesFor('desktop').element.querySelectorAll('tspan'),
      t => t.textContent,
    )
  }

  /** The outer radius of a sector, from its path. */
  radius(sector: SVGPathElement): number {
    return Number(/A (\d+(?:\.\d+)?),/.exec(sector.getAttribute('d')!.replace(/\s+/g, ' '))![1])
  }
}
