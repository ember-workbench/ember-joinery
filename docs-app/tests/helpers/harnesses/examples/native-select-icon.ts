import { NativeSelectHarness } from '@ember-joinery/test-support'

/** The select, with the paths of its icon. */
export class SortSelect extends NativeSelectHarness {
  get iconPaths(): SVGPathElement[] {
    return Array.from(this.icon.querySelectorAll('path'))
  }
}
