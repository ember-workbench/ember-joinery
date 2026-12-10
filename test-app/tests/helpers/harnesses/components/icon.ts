import { IconHarness } from '@ember-joinery/test-support'

/** An icon, with the elements it draws. */
export class DrawnIcon extends IconHarness {
  /** Every element inside the `<svg>`, in document order. */
  get drawn(): Element[] {
    return [...this.element.querySelectorAll('*')]
  }

  /** The first `<line>` the icon draws, or `null`. */
  get line(): Element | null {
    return this.element.querySelector('line')
  }

  /** The first `<circle>` the icon draws, or `null`. */
  get circle(): Element | null {
    return this.element.querySelector('circle')
  }
}
