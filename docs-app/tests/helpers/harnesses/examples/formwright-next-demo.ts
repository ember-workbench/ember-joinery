import { FormHarness, field } from '@ember-formwright/test-support'
import { ButtonHarness, CardHarness } from '@ember-joinery/test-support'
import { InputFieldHarness, form } from '@ember-joinery/formwright/test-support'

export class BugReport extends FormHarness {
  @field(InputFieldHarness) declare title: InputFieldHarness
  @field(InputFieldHarness) declare description: InputFieldHarness
}

/** The card, with its form and its one button, Submit. */
export class BugReportCard extends CardHarness {
  @form(BugReport, 'bug-report') declare report: BugReport

  get submitButton(): ButtonHarness {
    return this.find(ButtonHarness)
  }

  /** Whether the control of the field `name` is disabled. */
  isDisabled(name: 'title' | 'description'): boolean {
    return (this.report[name].control as HTMLInputElement).disabled
  }

  /** The form's Reset button, or `null`: the example has none. */
  get resetButton(): HTMLElement | null {
    return this.element.querySelector('[data-test-fw-reset]')
  }
}
