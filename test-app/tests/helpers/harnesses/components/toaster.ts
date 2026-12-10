import { ToastHarness } from '@ember-joinery/test-support'

/** A toast, with the elements inside its icon box. */
export class ToastWith extends ToastHarness {
  /** The `<svg>` in its icon box, or `null`. */
  get iconSvg(): SVGSVGElement | null {
    return this.icon?.querySelector('svg') ?? null
  }

  /** sonner's loader in its icon box, or `null`. */
  get loader(): HTMLElement | null {
    return this.icon?.querySelector<HTMLElement>('.sonner-loader') ?? null
  }

  /** The test's own star icon in its icon box, or `null`. */
  get star(): HTMLElement | null {
    return this.icon?.querySelector<HTMLElement>('[data-test-star]') ?? null
  }

  /** The circle in its icon's `<svg>`, or `null`. */
  get iconCircle(): Element | null {
    return this.iconSvg?.querySelector('circle') ?? null
  }
}
