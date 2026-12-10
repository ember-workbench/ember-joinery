import { Harness } from '@ember-joinery/test-support'

/** The test's Counter component: a button that adds one, and the count. */
export class CounterHarness extends Harness {
  static override component = 'counter'

  /** The count that the counter shows. */
  get count() {
    return Number(this.part('count').textContent)
  }

  /** Clicks the button that adds one. */
  async add() {
    await this.locate(this.part('add')).click()
  }
}
