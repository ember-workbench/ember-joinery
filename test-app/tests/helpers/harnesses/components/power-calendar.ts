import { PowerCalendarHarness } from '@ember-joinery/power-calendar/test-support'

/** A calendar, with the parts that the calendar harness does not name. */
export class CalendarHarness extends PowerCalendarHarness {
  /** The chevron icon in the previous-month button. */
  get previousChevron(): SVGElement {
    return this.previousButton.querySelector('svg')!
  }

  /** The first cell hidden by `@showDaysAround={{false}}`. */
  get hiddenCell(): HTMLElement {
    return this.element.querySelector<HTMLElement>('[data-hidden]')!
  }

  /** The day buttons of the week at `index`, counting from 0. */
  weekDays(index: number): HTMLButtonElement[] {
    return [...this.parts('week')[index]!.querySelectorAll('button')]
  }
}
