import { PolarChartHarness } from '@ember-joinery/chart/test-support'

/** The radar, with the first label on its angle axis. */
export class LabelledRadar extends PolarChartHarness {
  get firstAngleLabel(): SVGTextElement {
    return this.angleAxis!.querySelector('text')!
  }
}
