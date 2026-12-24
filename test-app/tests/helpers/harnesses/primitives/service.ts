import { Harness } from '@ember-joinery/test-support'

/** A button that adds one, and says what the count is when it shows it. */
export class IncrementHarness extends Harness {
  static override component = 'increment'

  /** The text of the button, with its white space collapsed. */
  get label(): string {
    return this.element.textContent!.replace(/\s+/g, ' ').trim()
  }

  /** Clicks the button, which adds one. */
  async add(): Promise<void> {
    await this.locate().click()
  }
}
