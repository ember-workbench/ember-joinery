import { FixtureHarness } from 'test-app/tests/helpers/fixture'

/** The test's own element with `data-test-<id>`, wherever a portal put it. */
export class PortalFixture extends FixtureHarness {
  /** Whether it is inside the element that `selector` finds. */
  isIn(selector: string): boolean {
    return Boolean(this.exists && this.element.parentElement?.closest(selector))
  }

  /** Whether it is inside the portal target named `name`. */
  isInTarget(name: string): boolean {
    return this.isIn(`[data-portal-name="${name}"]`)
  }

  /** Whether it is inside the element with `data-test-<id>`. */
  isInFixture(id: string): boolean {
    return this.isIn(`[data-test-${id}]`)
  }
}
