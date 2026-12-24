import { QuestionnaireHarness } from '@ember-joinery/test-support'

/** The headless questionnaire, with the parts of the active item that its harness does not give. */
export class HeadlessQuestionnaire extends QuestionnaireHarness {
  /** The active item's `<legend>`. */
  get legend(): HTMLLegendElement | null {
    return this.item().querySelector('legend')
  }

  /** The first part named `part` in the active item, or `null`. */
  partOf(part: string): HTMLElement | null {
    return this.own(part).find(element => this.item().contains(element)) ?? null
  }

  /** A fixed answer's label part. */
  choiceLabelPart(value: string): HTMLElement | null {
    return this.choice(value).querySelector('[data-test-jn-part="choice-label"]')
  }
}
