import { CalendarHarness } from '@ember-joinery/test-support'

/** The calendar harness, with the inner elements that these tests read. */
export class CalendarView extends CalendarHarness {
  /** The chevron icon in the previous-month button. */
  get previousChevron(): SVGElement | null {
    return this.previousButton.querySelector('svg')
  }

  /** The button in the cell of `date`, or `null` when the cell has none. */
  buttonIn(date: string): HTMLButtonElement | null {
    return this.cell(date).querySelector('button')
  }

  /** The chevrons that a `<:chevron>` block drew in the previous-month button, pointing `orientation`. */
  previousChevronsPointing(orientation: string): Element[] {
    return [...this.previousButton.querySelectorAll(`[data-orientation="${orientation}"]`)]
  }

  /** The chevrons that a `<:chevron>` block drew in the next-month button, pointing `orientation`. */
  nextChevronsPointing(orientation: string): Element[] {
    return [...this.nextButton.querySelectorAll(`[data-orientation="${orientation}"]`)]
  }

  /** The chevrons of the dropdowns that a `<:chevron>` block drew: they point down. */
  get dropdownChevrons(): Element[] {
    return [...this.element.querySelectorAll('[data-orientation="down"].rdp-chevron')]
  }
}
