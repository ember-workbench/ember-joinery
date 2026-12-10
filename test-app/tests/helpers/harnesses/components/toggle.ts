import { ToggleHarness } from '@ember-joinery/test-support'

/** A toggle, and the icon it holds. */
export class IconToggleHarness extends ToggleHarness {
  /** The toggle's icon, or `null` when it has none. */
  get icon(): SVGSVGElement | null {
    return this.element.querySelector('svg')
  }
}
