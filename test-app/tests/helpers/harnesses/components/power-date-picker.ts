import { DatePickerHarness } from '@ember-joinery/power-calendar/test-support'

/** The date picker harness, with the parts these tests read that it does not give. */
export class PickerHarness extends DatePickerHarness {
  /** The trigger's icon. */
  get icon(): SVGElement | null {
    return this.trigger.querySelector('svg')
  }

  /** The power calendar's root element in the open popover. */
  get calendarElement(): HTMLElement | null {
    return this.content?.querySelector<HTMLElement>('.jn-power-calendar') ?? null
  }

  /** The `<label>` that names the trigger. */
  get labelElement(): HTMLLabelElement | null {
    return this.trigger.labels?.[0] ?? null
  }

  /** Presses the trigger, also when it is disabled. */
  async pressTrigger(): Promise<void> {
    await this.locate(this.trigger)
      .click()
      .catch(() => {})
  }
}
