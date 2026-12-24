import { click } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The view switcher: the option marked current, the status line, and a click on an option. */
export class ViewSwitcherHarness extends Harness {
  static component = 'view-switcher'

  get current() {
    return this.parts('option')
      .find(option => option.getAttribute('aria-current') === 'page')
      ?.getAttribute('data-test-jn-value')
  }

  get status() {
    return this.part('status').textContent!.replace(/\s+/g, ' ').trim()
  }

  async choose(view: 'grid' | 'list' | 'default') {
    await click(this.part('option', view))
  }
}
