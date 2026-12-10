import { TooltipHarness } from '@ember-joinery/test-support'

/** A tooltip, with the `<svg>` that its arrow draws. */
export class ArrowTooltipHarness extends TooltipHarness {
  /** The `<svg>` in its arrow, or `null`. */
  get arrowSvg(): SVGElement | null {
    return this.arrow?.querySelector('svg') ?? null
  }
}
