import { ChartHarness } from '@ember-joinery/chart/test-support'

/** The chart, with the box that recharts puts its legend in. */
export class LegendChart extends ChartHarness {
  /** The inline colour of the first legend item's swatch. */
  get desktopSwatchColor(): string {
    return this.legend!.items[0]!.swatch!.style.backgroundColor
  }

  get legendWrapper(): HTMLElement {
    return this.wrapper.querySelector<HTMLElement>('.recharts-legend-wrapper')!
  }
}
