import { click } from '@ember/test-helpers'
import { RovingFocusGroupHarness } from '@ember-joinery/test-support'

/** The formatting toolbar: a roving focus group whose items are toggle buttons. */
export class FormattingToolbar extends RovingFocusGroupHarness {
  static named = 'formatting'

  isPressed(id: string) {
    return this.item(id).getAttribute('aria-pressed') === 'true'
  }

  async toggle(id: string) {
    await click(this.item(id))
  }
}
