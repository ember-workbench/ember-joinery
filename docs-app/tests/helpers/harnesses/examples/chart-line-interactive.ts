import { CardHarness } from '@ember-joinery/test-support'

/** The card, with the two buttons in its header that pick the line. */
export class ViewsCard extends CardHarness {
  get desktop(): HTMLButtonElement | null {
    return this.header.querySelectorAll('button')[0] ?? null
  }

  get mobile(): HTMLButtonElement | null {
    return this.header.querySelectorAll('button')[1] ?? null
  }
}
