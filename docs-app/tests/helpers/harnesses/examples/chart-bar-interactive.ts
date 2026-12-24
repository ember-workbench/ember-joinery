import { click } from '@ember/test-helpers'
import { CardHarness } from '@ember-joinery/test-support'

/** The card, with the two buttons in its header that choose the chart. */
export class InteractiveCard extends CardHarness {
  get desktop(): HTMLButtonElement {
    return this.header.querySelectorAll('button')[0]!
  }

  get mobile(): HTMLButtonElement {
    return this.header.querySelectorAll('button')[1]!
  }

  async showMobile(): Promise<void> {
    await click(this.mobile)
  }
}
