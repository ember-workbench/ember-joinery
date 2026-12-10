import { CalendarHarness } from '@ember-joinery/test-support'

/** The calendar harness, with the inner elements that these tests read. */
export class CalendarView extends CalendarHarness {
  /** The chevron icon in the previous-month button. */
  get previousChevron(): SVGElement | null {
    return this.previousButton.querySelector('svg')
  }

  /** The chevron icon in the next-month button. */
  get nextChevron(): SVGElement | null {
    return this.nextButton.querySelector('svg')
  }

  /** The head of the first grid, with the weekday names. */
  get head(): HTMLElement | null {
    return this.element.querySelector('thead')
  }

  /** The box that holds the months (`.rdp-months`). */
  get monthsBox(): HTMLElement | null {
    return this.element.querySelector('.rdp-months')
  }

  /** The box that holds the month buttons (`.rdp-nav`). */
  get nav(): HTMLElement | null {
    return this.element.querySelector('.rdp-nav')
  }

  /** The day buttons in the calendar. */
  get dayButtons(): HTMLElement[] {
    return [...this.element.querySelectorAll<HTMLElement>('button[data-test-jn-part="day-button"]')]
  }

  /** The caption that shows the month dropdown's choice. */
  get dropdownCaption(): HTMLElement | null {
    return this.element.querySelector('.rdp-dropdown_root .rdp-caption_label')
  }

  /** The box that holds the dropdowns (`.rdp-dropdowns`). */
  get dropdowns(): HTMLElement | null {
    return this.element.querySelector('.rdp-dropdowns')
  }

  /** The button in the cell of `date`, or `null` when the cell has none. */
  buttonIn(date: string): HTMLButtonElement | null {
    return this.cell(date).querySelector('button')
  }

  /** The first `<span>` in the button of `date`. */
  spanIn(date: string): HTMLSpanElement | null {
    return this.button(date).querySelector('span')
  }
}
