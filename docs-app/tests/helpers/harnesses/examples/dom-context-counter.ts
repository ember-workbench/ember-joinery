import { click } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

export class CounterHarness extends Harness {
  static component = 'counter'

  get count() {
    return Number(this.part('count').textContent)
  }

  get echo() {
    return this.part('echo').textContent!.trim()
  }

  async increment() {
    await click(this.part('increment'))
  }

  async decrement() {
    await click(this.part('decrement'))
  }
}
