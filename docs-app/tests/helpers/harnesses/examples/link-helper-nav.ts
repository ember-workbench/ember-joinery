import { click } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The nav: which link is current, which leave the guide, and following one. */
export class RoutingNavHarness extends Harness {
  static component = 'routing-nav'

  link(label: string) {
    const link = this.parts('link').find(element => element.textContent!.includes(label))
    if (!link) throw new Error(`no link "${label}"`)
    return link
  }

  get current() {
    return this.parts('link')
      .filter(link => link.getAttribute('aria-current') === 'page')
      .map(link => link.textContent!.trim())
  }

  async follow(label: string) {
    await click(this.link(label))
  }
}
