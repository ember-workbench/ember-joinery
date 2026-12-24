import { click } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

export class StoreHarness extends Harness {
  static component = 'store'

  get count() {
    return Number(this.part('count').textContent)
  }

  async act() {
    await click(this.part('action'))
  }
}
