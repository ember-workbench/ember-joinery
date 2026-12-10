import { TooltipHarness } from '@ember-joinery/test-support'

/** A tooltip, with the svg in its arrow. */
export class ArrowTooltip extends TooltipHarness {
  get arrowSvg(): SVGElement {
    return this.arrow!.querySelector('svg')!
  }
}
