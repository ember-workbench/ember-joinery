import { getRootElement } from '@ember/test-helpers'
import { PowerCalendarHarness } from '@ember-joinery/power-calendar/test-support'

/** The calendar, with the summary that the example shows under it. */
export class NightsCalendar extends PowerCalendarHarness {
  get summary(): string {
    return getRootElement().querySelector('p[aria-live]')!.textContent!.trim()
  }
}
