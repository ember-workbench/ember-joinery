import { click } from '@ember/test-helpers'
import { QuestionnaireHarness } from '@ember-joinery/test-support'

/** The questionnaire, with the text of an answer and the form's reset button. */
export class Questionnaire extends QuestionnaireHarness {
  /** The text in an item's input, or `null` when the item has none. */
  answer(name: string | null = this.activeItem): string | null {
    return this.input(name)?.value ?? null
  }

  /** Clicks the form's reset button. */
  async reset(): Promise<void> {
    await click(this.form.querySelector('button[type="reset"]')!)
  }
}
