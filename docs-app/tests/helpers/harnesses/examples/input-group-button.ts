import { ButtonHarness } from '@ember-joinery/test-support'

/** A button with an icon: the icon, and the first path that it draws. */
export class IconButton extends ButtonHarness {
  /** The button's icon. */
  get icon(): SVGSVGElement {
    return this.element.querySelector('svg')!
  }

  /** The `d` of the icon's first path. */
  get iconPath(): string | null {
    return this.element.querySelector('path')!.getAttribute('d')
  }
}
