import { CheckboxHarness } from '@ember-joinery/test-support'

/** The "select all" checkbox, with the path of its indicator icon. */
export class SelectAll extends CheckboxHarness {
  get indicatorPath(): SVGPathElement | null {
    return this.indicator?.querySelector('path') ?? null
  }
}
