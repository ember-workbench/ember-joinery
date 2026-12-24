import { PopoverHarness } from '@ember-joinery/test-support'

/** A popover, with the elements that the popover primitive tests put in its content and arrow. */
export class PopoverWith extends PopoverHarness {
  /** The test's `.po-probe` block in the content, sized by Radix's custom properties. */
  get probe(): HTMLElement | null {
    return this.content?.querySelector<HTMLElement>('.po-probe') ?? null
  }

  /** The first `<input>` in the content. */
  get input(): HTMLInputElement | null {
    return this.content?.querySelector('input') ?? null
  }

  /** The first `<button>` in the content. */
  get button(): HTMLButtonElement | null {
    return this.content?.querySelector('button') ?? null
  }

  /** The `<svg>` of the arrow. */
  get arrowSvg(): SVGSVGElement | null {
    return this.arrow?.querySelector('svg') ?? null
  }

  /** The triangle (`<polygon>`) that the arrow draws. */
  get arrowTriangle(): SVGPolygonElement | null {
    return this.arrow?.querySelector('polygon') ?? null
  }
}
