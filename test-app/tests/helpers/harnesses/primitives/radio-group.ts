import { FixtureHarness } from 'test-app/tests/helpers/fixture'

/** The form that the test renders, with `data-test-<id>`. */
export class TestForm extends FixtureHarness {
  /** The form element. */
  get form(): HTMLFormElement {
    return this.element as HTMLFormElement
  }

  /** Whether the form can submit: `checkValidity()`. */
  get isValid(): boolean {
    return this.form.checkValidity()
  }

  /** What the form submits, as name and value pairs. */
  get entries(): [string, string | File][] {
    return [...new FormData(this.form).entries()]
  }
}
