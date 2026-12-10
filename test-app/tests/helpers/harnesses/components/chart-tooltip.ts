import { ChartHarness, PolarChartHarness } from '@ember-joinery/chart/test-support'

/** The transition of the box Recharts moves the tooltip in: its property and its duration. */
function tooltipTransition(wrapper: HTMLElement): string[] {
  const box = wrapper.querySelector<HTMLElement>('.recharts-tooltip-wrapper')!
  return [box.style.transitionProperty, box.style.transitionDuration]
}

/** A cartesian chart, with the transition of its tooltip box. */
export class BarsHarness extends ChartHarness {
  /** The tooltip box's transition property and duration. */
  get tooltipTransition(): string[] {
    return tooltipTransition(this.wrapper)
  }
}

/** A polar chart, with the transition of its tooltip box. */
export class RadarHarness extends PolarChartHarness {
  /** The tooltip box's transition property and duration. */
  get tooltipTransition(): string[] {
    return tooltipTransition(this.wrapper)
  }
}
