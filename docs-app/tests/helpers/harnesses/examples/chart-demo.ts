import { CardHarness } from '@ember-joinery/test-support'

/** The card, with the buttons in its header that pick the series. */
export class ChartCard extends CardHarness {
  /** The header's buttons: Desktop, then Mobile. */
  get toggles(): HTMLButtonElement[] {
    return [...this.header.querySelectorAll('button')]
  }
}
