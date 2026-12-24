import { ChartLegendHarness } from '@ember-joinery/chart/test-support'

/** The legend, with the icons that it shows in place of swatches. */
export class IconLegendHarness extends ChartLegendHarness {
  get icons(): SVGSVGElement[] {
    return [...this.element.querySelectorAll('svg')]
  }
}
