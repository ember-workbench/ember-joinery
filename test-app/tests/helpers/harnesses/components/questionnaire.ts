import { QuestionnaireHarness } from '@ember-joinery/test-support'

/** The questionnaire, with the styled parts that its harness does not give. */
export class StyledQuestionnaireHarness extends QuestionnaireHarness {
  /** The first element with `data-slot="<slot>"` in `within` (the form by default), or `null`. */
  slot(slot: string, within: Element = this.form): HTMLElement | null {
    return within.querySelector(`[data-slot="${slot}"]`)
  }

  /** The icon (`svg`) in `within`, or `null`. */
  icon(within: Element | null): SVGSVGElement | null {
    return within?.querySelector('svg') ?? null
  }

  /** An item's `<legend>`: the active item's by default. */
  legend(name?: string): HTMLLegendElement | null {
    return this.item(name).querySelector('legend')
  }

  /** The first part named `part` in an item (the active one by default), or `null`. */
  partIn(part: string, name?: string): HTMLElement | null {
    const item = this.item(name)
    return this.own(part).find(element => item.contains(element)) ?? null
  }
}
