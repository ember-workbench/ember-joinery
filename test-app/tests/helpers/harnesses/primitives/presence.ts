import { FixtureHarness } from 'test-app/tests/helpers/fixture'

/** The test's own element with `data-test-<id>`, and whether it shows. */
export class PresenceFixture extends FixtureHarness {
  /** Whether it takes up room on the page, as qunit-dom's `isVisible()` reads it. */
  get isVisible(): boolean {
    const element = this.element
    return Boolean(element.offsetWidth || element.offsetHeight || element.getClientRects().length)
  }
}
