import { click } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

export class SpotlightHarness extends Harness {
  static override component = 'spotlight'

  card(name: string) {
    return this.part('card', name)
  }

  async press(name: string) {
    await click(this.card(name).querySelector('button')!)
  }
}
