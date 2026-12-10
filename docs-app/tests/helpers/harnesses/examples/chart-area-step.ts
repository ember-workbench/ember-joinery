import { ChartTooltipHarness } from '@ember-joinery/chart/test-support'

/** The chart's tooltip, with the icons it shows in place of the indicators. */
export class IconTooltip extends ChartTooltipHarness {
  get icon(): SVGSVGElement | null {
    return this.element.querySelector('svg')
  }

  get icons(): SVGSVGElement[] {
    return Array.from(this.element.querySelectorAll('svg'))
  }
}
