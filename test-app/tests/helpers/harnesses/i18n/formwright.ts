import { RootHarness } from 'test-app/tests/helpers/fixture'

/** All that the test renders, and the controls of the form in it. */
export class FormPageHarness extends RootHarness {
  /** The trigger of the date picker. */
  get pickerTrigger(): HTMLElement | null {
    return this.element.querySelector('[data-slot="popover-trigger"], button[aria-haspopup]')
  }

  /** The first text input. */
  get input(): HTMLInputElement | null {
    return this.element.querySelector('input[data-slot="input"]')
  }

  /** The value of the first text input. */
  get inputValue(): string | undefined {
    return this.input?.value
  }

  /** The month grid of the calendar, in its popover. */
  get grid(): HTMLElement | null {
    return document.querySelector('[role="grid"]')
  }
}
