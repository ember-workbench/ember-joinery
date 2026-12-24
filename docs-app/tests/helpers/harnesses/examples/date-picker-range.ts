import { DatePickerHarness } from '@ember-joinery/test-support'

/** A date picker, with the icons in its trigger. */
export class DatePicker extends DatePickerHarness {
  get triggerIcons(): SVGElement[] {
    return [...this.trigger.querySelectorAll('svg')]
  }
}
