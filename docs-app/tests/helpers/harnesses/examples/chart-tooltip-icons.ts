import { ChartTooltipHarness } from '@ember-joinery/chart/test-support'

/** The chart's tooltip, with the icons it shows in place of the indicators. */
export class IconTooltip extends ChartTooltipHarness {
  get icons(): SVGSVGElement[] {
    return Array.from(this.element.querySelectorAll('svg'))
  }
}
