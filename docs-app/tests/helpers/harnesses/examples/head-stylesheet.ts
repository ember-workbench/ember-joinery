import { click } from '@ember/test-helpers'
import { DocumentHarness, Harness } from '@ember-joinery/test-support'

export class ContrastHarness extends Harness {
  static component = 'contrast'

  get isOn() {
    return this.part('toggle').getAttribute('aria-pressed') === 'true'
  }

  get outlined() {
    return getComputedStyle(this.part('text')).outlineStyle === 'solid'
  }

  async toggle() {
    await click(this.part('toggle'))
  }
}

/** The page, with the example's stylesheet in `<head>`. */
export class Page extends DocumentHarness {
  /** The example's stylesheet, or `null` when it is not in `<head>`. */
  get stylesheet(): HTMLStyleElement | null {
    return document.head.querySelector('style[data-test-head-stylesheet]')
  }
}
