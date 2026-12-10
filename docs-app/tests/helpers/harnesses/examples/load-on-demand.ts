import { getRootElement } from '@ember/test-helpers'
import { DocumentHarness, Harness } from '@ember-joinery/test-support'

export class RevenueHarness extends Harness {
  static component = 'revenue'

  get caption() {
    return this.element.querySelector('figcaption')!.textContent!.trim()
  }

  get total() {
    return this.part('total').textContent!.trim()
  }
}

/** The test's page: the loading state, while there is one. */
export class ExamplePage extends DocumentHarness {
  get status(): Element | null {
    return getRootElement().querySelector('[role="status"]')
  }
}
