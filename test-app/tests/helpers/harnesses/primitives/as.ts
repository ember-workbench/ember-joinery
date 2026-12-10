import { FixtureHarness } from 'test-app/tests/helpers/fixture'

/** The test's own wrapper element, with the first `<button>` in it. */
export class Stage extends FixtureHarness {
  /** The first `<button>` in the wrapper, or `null`. */
  get button(): HTMLButtonElement | null {
    return this.element.querySelector('button')
  }
}
