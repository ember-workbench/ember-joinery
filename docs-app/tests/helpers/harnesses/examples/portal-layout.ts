import { Harness } from '@ember-joinery/test-support'

/** The example, in a root of the test's own: what each region of its layout holds. */
export class LayoutHarness extends Harness {
  static override component = 'portal-layout'

  get header() {
    return this.#region('header')
  }

  get main() {
    return this.#region('main')
  }

  get sidebar() {
    return this.#region('sidebar')
  }

  get footer() {
    return this.#region('footer')
  }

  /** What a region holds, a line per portal. */
  #region(name: string): string[] {
    return this.element
      .querySelector(`.${name}-container`)!
      .textContent!.split('\n')
      .map(line => line.trim())
      .filter(Boolean)
  }
}
