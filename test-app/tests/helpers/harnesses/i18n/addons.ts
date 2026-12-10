import { RootHarness } from 'test-app/tests/helpers/fixture'

/** All that the test renders, and the parts of the add-ons in it. */
export class AddonsPageHarness extends RootHarness {
  /** The carousel's root. */
  get carousel(): HTMLElement | null {
    return this.element.querySelector('[data-slot="carousel"]')
  }

  /** The calendar's root. */
  get calendar(): HTMLElement | null {
    return this.element.querySelector('[data-slot="calendar"]')
  }

  /** The control named "Back". */
  get back(): HTMLElement | null {
    return this.element.querySelector('[aria-label="Back"]')
  }
}
