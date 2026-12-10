import { RootHarness } from 'test-app/tests/helpers/fixture'

/** The test root, with the element that a `TooltipProvider` renders. */
export class ProviderPageHarness extends RootHarness {
  /** The provider's element (`data-jn-tooltip-provider`), or `null`. */
  get provider(): HTMLElement | null {
    return this.element.querySelector<HTMLElement>('[data-jn-tooltip-provider]')
  }
}
