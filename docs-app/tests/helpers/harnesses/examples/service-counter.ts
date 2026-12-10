import { click } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The example's shop: a button per item, and the cart's count. */
export class ShopHarness extends Harness {
  static component = 'shop'

  get count() {
    return Number(this.part('count').textContent)
  }

  async add(item: string) {
    await click(this.part('add', item))
  }
}
