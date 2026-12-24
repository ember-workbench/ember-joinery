import { SpinnerHarness as BaseSpinnerHarness } from '@ember-joinery/test-support'

/** A spinner, with the paths it draws. */
export class SpinnerHarness extends BaseSpinnerHarness {
  /** The `d` of every path it draws, to tell one icon from another. */
  get paths(): string[] {
    return [...this.element.querySelectorAll('path')].map(path => path.getAttribute('d') ?? '')
  }
}
