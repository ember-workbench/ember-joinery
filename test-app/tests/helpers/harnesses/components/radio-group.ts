import { RadioGroupHarness } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

/** A radio group, with the dot that shows its choice. */
export class DottedRadioGroup extends RadioGroupHarness {
  /** Each `data-slot="radio-group-indicator"` in the group. */
  get indicators(): Element[] {
    return [...this.element.querySelectorAll('[data-slot="radio-group-indicator"]')]
  }

  /** Each dot icon in the group. */
  get icons(): Element[] {
    return [...this.element.querySelectorAll('.jn-radio-group-indicator-icon')]
  }

  /** The dot icon of the item with this value. */
  dotOf(value: string): Element {
    return this.item(value).querySelector('.jn-radio-group-indicator-icon')!
  }
}

/** The form that the test renders, with `data-test-<id>`. */
export class TestForm extends FixtureHarness {
  /** What the form submits, as name and value pairs. */
  get entries(): [string, string | File][] {
    return [...new FormData(this.element as HTMLFormElement).entries()]
  }
}
