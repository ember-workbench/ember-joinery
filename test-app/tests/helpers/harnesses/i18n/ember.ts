import { CalendarHarness } from '@ember-joinery/test-support'

/** A calendar, read by its first month. */
export class FirstMonthHarness extends CalendarHarness {
  /** The first month's grid. */
  get grid(): HTMLTableElement | undefined {
    return this.grids[0]
  }
}
