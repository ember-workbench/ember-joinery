import { click } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

export class ScrollLockPanelHarness extends Harness {
  static override component = 'scroll-lock-panel'

  get panel() {
    return this.queryPart('panel')
  }

  async toggle() {
    await click(this.part('toggle'))
  }
}
