import { AlertHarness } from '@ember-joinery/test-support'

/** The alert, with its parts as elements and its icon. */
export class AlertParts extends AlertHarness {
  /** The title part, as an element. */
  get titlePart(): HTMLElement {
    return this.part('title')
  }

  /** The description part, as an element. */
  get descriptionPart(): HTMLElement {
    return this.part('description')
  }

  /** The svg of the alert's icon, or `null` when it has none. */
  get icon(): SVGSVGElement | null {
    return this.element.querySelector('svg')
  }
}
