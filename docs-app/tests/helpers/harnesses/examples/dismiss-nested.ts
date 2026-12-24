import { click } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The example: a button, its panel, and the nested panel the panel's button opens. */
export class NestedPanelsHarness extends Harness {
  static component = 'nested-panels'

  get panel() {
    return this.queryPart('panel')
  }

  get morePanel() {
    return this.queryPart('more-panel')
  }

  async openBoth() {
    await click(this.part('trigger'))
    await click(this.part('more-trigger'))
  }
}
