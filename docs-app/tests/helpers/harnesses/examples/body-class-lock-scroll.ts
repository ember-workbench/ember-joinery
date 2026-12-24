import { click } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

export class ScrollLockHarness extends Harness {
  static component = 'scroll-lock'

  get status() {
    return this.part('status').textContent!.replace(/\s+/g, ' ').trim()
  }

  async toggle() {
    await click(this.part('toggle'))
  }
}
