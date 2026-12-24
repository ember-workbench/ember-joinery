import { Harness } from '@ember-joinery/test-support'

/** The example's card. Its note renders in the tray, and the harness follows it there. */
export class CardHarness extends Harness {
  static component = 'card'

  get note() {
    return this.part('note')
  }

  /** The tray that holds the note, or `null` when the note is not in a tray. */
  get tray(): Element | null {
    return this.note.closest('[aria-label="Tray"]')
  }
}
