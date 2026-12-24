import { IconHarness } from '@ember-joinery/test-support'

/** The icon, with the first path that it draws. */
export class DrawnIcon extends IconHarness {
  /** The `d` of the icon's first path. */
  get drawing(): string | null {
    return this.element.querySelector('path')!.getAttribute('d')
  }
}
