import { triggerEvent } from '@ember/test-helpers'
import { InputHarness } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

/** An input that can end the composition of an input method. */
export class ComposingInputHarness extends InputHarness {
  /** Sends `compositionend`, as an input method does when it is done. */
  async endComposition(): Promise<void> {
    await triggerEvent(this.control, 'compositionend')
  }
}

/** The test's own form, with `data-test-form`. */
export class FormHarness extends FixtureHarness {
  constructor() {
    super('form')
  }

  /** Sends a `reset` event, as a reset that the page asks for. */
  async sendReset(): Promise<void> {
    await triggerEvent(this.element, 'reset')
  }
}
