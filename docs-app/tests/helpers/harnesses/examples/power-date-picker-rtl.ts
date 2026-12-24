import { DatePickerHarness } from '@ember-joinery/power-calendar/test-support'

/** A date picker, with the chevron in its trigger. */
export class DatePicker extends DatePickerHarness {
  get chevron(): SVGElement | null {
    return this.trigger.querySelector('svg')
  }
}
