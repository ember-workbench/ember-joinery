import { NativeSelectHarness } from '@ember-joinery/test-support'

/** The native select, with its first group and the path of its icon as elements. */
export class NativeSelectParts extends NativeSelectHarness {
  /** The first `<optgroup>` of the select. */
  get optgroup(): HTMLOptGroupElement | null {
    return this.control.querySelector('optgroup')
  }

  /** The first path of the icon's svg: it shows which icon it is. */
  get iconPath(): SVGPathElement | null {
    return this.icon.querySelector('path')
  }
}
