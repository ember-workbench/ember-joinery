import { click } from '@ember/test-helpers'
import { DialogHarness } from '@ember-joinery/test-support'

/** The dialog, with the field and the Save button of its own content. */
export class HeadlessDialog extends DialogHarness {
  get field(): HTMLInputElement | null {
    return this.content?.querySelector('input') ?? null
  }

  get save(): HTMLButtonElement {
    return this.content!.querySelectorAll('button')[1]!
  }

  async pressSave(): Promise<void> {
    await click(this.save)
  }
}
