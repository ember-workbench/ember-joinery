import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import { modifier } from 'ember-modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  isoDate,
  parseIsoDate,
  type CalendarValue,
  type DateRange,
} from '@ember-joinery/primitives/calendar'
import { Calendar, Card } from '@ember-joinery/ember'
import { tab, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { CalendarView } from 'test-app/tests/helpers/harnesses/components/calendar'

const day = parseIsoDate
// Thursday 15 January 2026; the month's grid runs from Sunday 28 December to Saturday 31 January.
const TODAY = day('2026-01-15')

/** A record of each `@onValueChange`, and the value it last heard. */
class Changes {
  @tracked value: CalendarValue = undefined
  calls: CalendarValue[] = []
  record = (value: CalendarValue) => {
    this.calls.push(value)
    this.value = value
  }
}

function isos(
  value: CalendarValue,
): string | string[] | { from?: string; to?: string } | undefined {
  if (value === undefined) return undefined
  if (value instanceof Date) return isoDate(value)
  if (Array.isArray(value)) return value.map(isoDate)
  const range = value as DateRange
  return {
    from: range.from ? isoDate(range.from) : undefined,
    to: range.to ? isoDate(range.to) : undefined,
  }
}

const px = (value: string) => Number.parseFloat(value)

/** Ends the transitions an element is running (a Button's `transition-all`), to read where they go. */
function finishTransitions(element: Element): void {
  for (const animation of element.getAnimations()) animation.finish()
}

module('Integration | components | calendar', function (hooks) {
  setupRenderingTest(hooks)

  test("it renders upstream's markup: classes, slots and data attributes", async function () {
    await render(
      <template>
        <Calendar @mode="single" @today={{TODAY}} @name="plain" class="rounded-lg border" />
      </template>,
    )
    const calendar = new CalendarView('plain')
    await calendar.classesOf().should.include('jn-calendar')
    await calendar.classesOf().should.include('group/calendar')
    await calendar.classesOf().should.include('rdp-root')
    // your class goes on the root
    await calendar.classesOf().should.include('rounded-lg')
    await calendar.attributeOf('element', 'data-slot').should.equal('calendar')
    await calendar.attributeOf('element', 'data-mode').should.equal('single')
    await calendar.attributeOf('element', 'data-multiple-months').should.be.null()
    await calendar.read('mode').should.equal('single')
    await calendar.read('caption').should.equal('January 2026')
    await calendar.read('months').should.eql(['2026-01-01'])
    await calendar.read('weekdays').should.eql(['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'])
    await the(calendar.weekdayLabels.slice(0, 2)).should.eql(['Sunday', 'Monday'])
    // five whole weeks
    await the(calendar.cells).should.have.length(35)
    // outside days are shown, as upstream sets
    await calendar.read('isOutside', '2025-12-28').should.be.true()
    await calendar.classesOf(calendar.cell('2025-12-28')).should.include('rdp-outside')

    const cell = calendar.cell('2026-01-15')
    await calendar.classesOf(cell).should.include('group/day')
    await calendar.classesOf(cell).should.include('rdp-day')
    await calendar.classesOf(cell).should.include('rdp-today')
    await calendar.attributeOf(cell, 'role').should.equal('gridcell')
    await calendar.attributeOf(cell, 'data-day').should.equal('2026-01-15')
    await calendar.attributeOf(cell, 'data-today').should.equal('true')
    await calendar.classesOf(calendar.button('2026-01-15')).should.include('jn-button')
    await calendar
      .classesOf(calendar.button('2026-01-15'))
      .should.include('jn-button-variant-ghost')
    await calendar.classesOf(calendar.button('2026-01-15')).should.include('jn-button-size-icon')
    await calendar.classesOf(calendar.button('2026-01-15')).should.include('jn-calendar-day-button')
    await calendar.attributeOf(calendar.button('2026-01-15'), 'data-slot').should.equal('button')
    await calendar.attributeOf(calendar.button('2026-01-15'), 'data-size').should.equal('icon')
    await calendar
      .attributeOf(calendar.button('2026-01-15'), 'data-selected-single')
      .should.equal('false')
    await calendar
      .attributeOf(calendar.button('2026-01-15'), 'data-range-start')
      .should.equal('false')
    await calendar
      .attributeOf(calendar.button('2026-01-15'), 'data-day')
      .should.equal(TODAY.toLocaleDateString('en-US'))
    await calendar
      .attributeOf(calendar.button('2026-01-15'), 'aria-label')
      .should.equal('Today, Thursday, January 15, 2026')
    await calendar.textOf(calendar.button('2026-01-15')).should.equal('15')
    await calendar.classesOf('previousButton').should.include('jn-button-variant-ghost')
    await calendar.classesOf('previousButton').should.include('jn-button-size-default')
    await calendar.classesOf('previousButton').should.include('rdp-button_previous')
    await calendar
      .attributeOf('previousButton', 'aria-label')
      .should.equal('Go to the Previous Month')
    await calendar.attributeOf('nextButton', 'aria-label').should.equal('Go to the Next Month')
    await calendar.classesOf('previousChevron').should.include('jn-rtl-flip')
    await calendar.classesOf('previousChevron').should.include('rdp-chevron')
    await calendar.attributeOf(calendar.grids[0] ?? null, 'aria-label').should.equal('January 2026')
    await calendar
      .attributeOf(calendar.grids[0] ?? null, 'aria-multiselectable')
      .should.equal('false')
    await calendar.attributeOf('head', 'aria-hidden').should.equal('true')
    await a11yAudit()
  })

  test('its style sheet sizes the cells from --cell-size, without Tailwind', async function () {
    await render(
      <template>
        <Calendar @mode="single" @today={{TODAY}} @defaultValue={{day "2026-01-12"}} />
      </template>,
    )
    const calendar = new CalendarView()
    const root = getComputedStyle(calendar.element)
    // Nova's p-2
    await the(root.paddingTop).should.equal('8px')
    const parent = calendar.element.parentElement!.offsetWidth
    // w-fit
    await the(calendar.element.offsetWidth < parent).should.be.true()
    const button = calendar.button('2026-01-13')
    // min-w-(--cell-size): 28px in Nova
    await the(button.offsetWidth).should.equal(28)
    // aspect-square
    await the(button.offsetHeight).should.equal(28)
    await calendar.styleOf('monthsBox', 'display').should.equal('flex')
    await calendar.styleOf('nav', 'position').should.equal('absolute')
    const weekday = getComputedStyle(calendar.parts('weekday')[0]!)
    // text-[0.8rem]
    await the(weekday.fontSize).should.equal('12.8px')
    await the(weekday.fontWeight).should.equal('400')
    const selected = getComputedStyle(calendar.button('2026-01-12'))
    const today = getComputedStyle(calendar.cell('2026-01-15'))
    // a selected day is filled
    await the(selected.backgroundColor).should.not.equal('rgba(0, 0, 0, 0)')
    // today's cell is muted
    await the(today.backgroundColor).should.not.equal('rgba(0, 0, 0, 0)')
    // outside days are muted
    await the(getComputedStyle(calendar.cell('2025-12-28')).color).should.equal(
      getComputedStyle(calendar.parts('weekday')[0]!).color,
    )
    await a11yAudit()
  })

  module('single', function () {
    test('uncontrolled: a press selects a day, and another press on it lets it go', async function () {
      const changes = new Changes()
      await render(
        <template>
          <Calendar
            @mode="single"
            @today={{TODAY}}
            @defaultValue={{day "2026-01-05"}}
            @onValueChange={{changes.record}}
          />
        </template>,
      )
      const calendar = new CalendarView()
      await calendar.read('selectedDays').should.eql(['2026-01-05'])
      await calendar.select('2026-01-20')
      await calendar.read('selectedDays').should.eql(['2026-01-20'])
      await the(isos(changes.value)).should.equal('2026-01-20')
      await calendar
        .attributeOf(calendar.button('2026-01-20'), 'data-selected-single')
        .should.equal('true')
      await calendar
        .read('dayLabel', '2026-01-20')
        .should.equal('Tuesday, January 20, 2026, selected')
      await calendar.select('2026-01-20')
      await calendar.read('selectedDays').should.eql([])
      await the(changes.value).should.equal(undefined)
      await a11yAudit()
    })

    test('controlled: it shows @value, even unset, and asks @onValueChange for each change', async function () {
      class State {
        @tracked value: Date | undefined = undefined
        calls: CalendarValue[] = []
        change = (value: CalendarValue) => this.calls.push(value)
      }
      const state = new State()
      await render(
        <template>
          <Calendar
            @mode="single"
            @today={{TODAY}}
            @value={{state.value}}
            @onValueChange={{state.change}}
          />
        </template>,
      )
      const calendar = new CalendarView()
      await calendar.select('2026-01-08')
      // nothing changes until @value does
      await calendar.read('selectedDays').should.eql([])
      await the(state.calls.map(isos)).should.eql(['2026-01-08'])
      state.value = day('2026-01-09')
      await rerender()
      await calendar.read('selectedDays').should.eql(['2026-01-09'])
      state.value = undefined
      await rerender()
      // cleared by the caller
      await calendar.read('selectedDays').should.eql([])
      await a11yAudit()
    })

    test('@required keeps the selected day when it is pressed again', async function () {
      await render(
        <template>
          <Calendar
            @mode="single"
            @required={{true}}
            @today={{TODAY}}
            @defaultValue={{day "2026-01-05"}}
          />
        </template>,
      )
      const calendar = new CalendarView()
      await calendar.attributeOf('element', 'data-required').should.equal('true')
      await calendar.select('2026-01-05')
      await calendar.read('selectedDays').should.eql(['2026-01-05'])
      await a11yAudit()
    })

    test('without @mode the days are text, named for assistive technology', async function () {
      await render(<template><Calendar @today={{TODAY}} /></template>)
      const calendar = new CalendarView()
      await calendar.read('dayButtons').should.have.length(0)
      await calendar
        .read('dayLabel', '2026-01-15')
        .should.equal('Today, Thursday, January 15, 2026')
      await calendar.read('dayText', '2026-01-16').should.equal('16')
      await a11yAudit()
    })
  })

  module('multiple', function () {
    test('presses add and remove days; @max starts again, @min keeps the last', async function () {
      const changes = new Changes()
      await render(
        <template>
          <Calendar
            @mode="multiple"
            @today={{TODAY}}
            @min={{1}}
            @max={{2}}
            @value={{changes.value}}
            @onValueChange={{changes.record}}
            @name="multi"
          />
        </template>,
      )
      const calendar = new CalendarView('multi')
      await calendar
        .attributeOf(calendar.grids[0] ?? null, 'aria-multiselectable')
        .should.equal('true')
      await calendar.selectAll('2026-01-05', '2026-01-07')
      await calendar.read('selectedDays').should.eql(['2026-01-05', '2026-01-07'])
      await calendar.select('2026-01-09')
      // past @max, a press starts again
      await calendar.read('selectedDays').should.eql(['2026-01-09'])
      await calendar.select('2026-01-09')
      // @min keeps it
      await calendar.read('selectedDays').should.eql(['2026-01-09'])
      await calendar.select('2026-01-10')
      await calendar.select('2026-01-09')
      await calendar.read('selectedDays').should.eql(['2026-01-10'])
      await the(isos(changes.value)).should.eql(['2026-01-10'])
      await a11yAudit()
    })
  })

  module('range', function () {
    test('two presses make a range, marked start, middle and end', async function () {
      const changes = new Changes()
      await render(
        <template>
          <Calendar
            @mode="range"
            @today={{TODAY}}
            @value={{changes.value}}
            @onValueChange={{changes.record}}
          />
        </template>,
      )
      const calendar = new CalendarView()
      await calendar.select('2026-01-12')
      await the(isos(changes.value)).should.eql({ from: '2026-01-12', to: '2026-01-12' })
      await calendar.select('2026-01-16')
      await the(isos(changes.value)).should.eql({ from: '2026-01-12', to: '2026-01-16' })
      await calendar
        .read('selectedDays')
        .should.eql(['2026-01-12', '2026-01-13', '2026-01-14', '2026-01-15', '2026-01-16'])
      await calendar.read('rangePosition', '2026-01-12').should.equal('start')
      await calendar.read('rangePosition', '2026-01-14').should.equal('middle')
      await calendar.read('rangePosition', '2026-01-16').should.equal('end')
      await calendar.classesOf(calendar.cell('2026-01-12')).should.include('rdp-range_start')
      await calendar.classesOf(calendar.cell('2026-01-14')).should.include('rdp-range_middle')
      const start = getComputedStyle(calendar.cell('2026-01-12'), '::after')
      // the start's cell reaches toward the next
      await the(start.position).should.equal('absolute')
      finishTransitions(calendar.button('2026-01-14'))
      const middle = getComputedStyle(calendar.button('2026-01-14'))
      // rounded-none in the middle
      await the(middle.borderTopLeftRadius).should.equal('0px')
      await calendar.select('2026-01-05')
      // an earlier press moves the start
      await the(isos(changes.value)).should.eql({ from: '2026-01-05', to: '2026-01-16' })
      await a11yAudit()
    })

    test('@excludeDisabled starts again when a range would cross a disabled day', async function () {
      const disabled = [day('2026-01-14')]
      await render(
        <template>
          <Calendar
            @mode="range"
            @today={{TODAY}}
            @disabled={{disabled}}
            @excludeDisabled={{true}}
          />
        </template>,
      )
      const calendar = new CalendarView()
      await calendar.selectAll('2026-01-12', '2026-01-16')
      await calendar.read('selectedDays').should.eql(['2026-01-16'])
      await a11yAudit()
    })
  })

  test('@disabled and @hidden take matchers; a disabled day is a disabled button', async function () {
    const isWeekend = (date: Date) => date.getDay() === 0 || date.getDay() === 6
    const hidden = { before: day('2026-01-04') }
    await render(
      <template>
        <Calendar @mode="single" @today={{TODAY}} @disabled={{isWeekend}} @hidden={{hidden}} />
      </template>,
    )
    const calendar = new CalendarView()
    await calendar.read('isDisabled', '2026-01-10').should.be.true()
    await the(calendar.button('2026-01-10').disabled).should.be.true()
    await calendar.classesOf(calendar.cell('2026-01-10')).should.include('rdp-disabled')
    await calendar.read('isDisabled', '2026-01-12').should.be.false()
    await calendar.read('isHidden', '2026-01-02').should.be.true()
    await calendar.read('buttonIn', '2026-01-02').should.be.null()
    await the(getComputedStyle(calendar.cell('2026-01-02')).visibility).should.equal('hidden')
    await a11yAudit()
  })

  test('@onDayClick hears every press; @onValueChange hears the day pressed too', async function () {
    const clicks: string[] = []
    const details: string[] = []
    const onDayClick = (date: Date, modifiers: { selected: boolean }) =>
      clicks.push(`${isoDate(date)} ${modifiers.selected ? 'selected' : 'not selected'}`)
    const onValueChange = (_value: CalendarValue, change: { date: Date }) =>
      details.push(isoDate(change.date))
    await render(
      <template>
        <Calendar
          @mode="single"
          @today={{TODAY}}
          @defaultValue={{day "2026-01-05"}}
          @onDayClick={{onDayClick}}
          @onValueChange={{onValueChange}}
        />
      </template>,
    )
    const calendar = new CalendarView()
    await calendar.select('2026-01-05')
    await calendar.select('2026-01-06')
    await the(clicks).should.eql(['2026-01-05 selected', '2026-01-06 not selected'])
    await the(details).should.eql(['2026-01-05', '2026-01-06'])
    await the(calendar.selected.map(isoDate)).should.eql(['2026-01-06'])
    await calendar.read('monthLabels').should.eql(['January 2026'])
    await a11yAudit()
  })

  test('@hideNavigation, @hideWeekdays and @disableNavigation', async function () {
    await render(
      <template>
        <Calendar
          @mode="single"
          @today={{TODAY}}
          @hideNavigation={{true}}
          @hideWeekdays={{true}}
          @name="bare"
        />
        <Calendar
          @mode="single"
          @today={{TODAY}}
          @captionLayout="dropdown"
          @disableNavigation={{true}}
          @name="fixed"
        />
      </template>,
    )
    const bare = new CalendarView('bare')
    await bare.read('queryPart', 'nav').should.equal(null)
    await bare.read('weekdays').should.eql([])
    const fixed = new CalendarView('fixed')
    await fixed.read('canGoNext').should.be.false()
    await fixed.read('canGoPrevious').should.be.false()
    await the(fixed.monthDropdown()!.disabled).should.be.true()
    await fixed.focus('2026-01-31')
    await fixed.press('ArrowRight')
    // the keys stay in the month shown
    await fixed.read('caption').should.equal('January 2026')
    await fixed.read('focusedDay').should.equal('2026-01-31')
    await a11yAudit({ rules: { 'landmark-unique': { enabled: false } } })
  })

  test('@modifiers and @modifiersClassNames mark days of your own', async function () {
    const booked = [day('2026-01-20'), day('2026-01-21')]
    await render(
      <template>
        <Calendar
          @mode="single"
          @today={{TODAY}}
          @modifiers={{hash booked=booked}}
          @modifiersClassNames={{hash booked="is-booked"}}
        />
      </template>,
    )
    const calendar = new CalendarView()
    await calendar.classesOf(calendar.cell('2026-01-20')).should.include('is-booked')
    await calendar.classesOf(calendar.cell('2026-01-22')).should.not.include('is-booked')
    await a11yAudit()
  })

  module('navigation', function () {
    test('the buttons move a month, and @onMonthChange hears each', async function () {
      const months: string[] = []
      const record = (month: Date) => months.push(isoDate(month))
      await render(
        <template><Calendar @mode="single" @today={{TODAY}} @onMonthChange={{record}} /></template>,
      )
      const calendar = new CalendarView()
      await calendar.next()
      await calendar.read('caption').should.equal('February 2026')
      await calendar.previous()
      await calendar.previous()
      await calendar.read('caption').should.equal('December 2025')
      await the(months).should.eql(['2026-02-01', '2026-01-01', '2025-12-01'])
      await a11yAudit()
    })

    test('@month controls the month shown', async function () {
      class State {
        @tracked month = day('2026-03-10')
      }
      const state = new State()
      const go = (month: Date) => (state.month = month)
      await render(
        <template>
          <Calendar @mode="single" @today={{TODAY}} @month={{state.month}} @onMonthChange={{go}} />
        </template>,
      )
      const calendar = new CalendarView()
      await calendar.read('caption').should.equal('March 2026')
      state.month = day('2026-07-01')
      await rerender()
      await calendar.read('caption').should.equal('July 2026')
      await calendar.next()
      await calendar.read('caption').should.equal('August 2026')
      await a11yAudit()
    })

    test('@startMonth and @endMonth bound it: the buttons are aria-disabled at the ends', async function () {
      const start = day('2025-12-01')
      const end = day('2026-02-01')
      await render(
        <template>
          <Calendar
            @mode="single"
            @today={{TODAY}}
            @defaultMonth={{end}}
            @startMonth={{start}}
            @endMonth={{end}}
          />
        </template>,
      )
      const calendar = new CalendarView()
      await calendar.read('canGoNext').should.be.false()
      await calendar.attributeOf('nextButton', 'aria-disabled').should.equal('true')
      await calendar.attributeOf('nextButton', 'tabindex').should.equal('-1')
      // aria-disabled:opacity-50
      await calendar.styleOf('nextButton', 'opacity').should.equal('0.5')
      await calendar.next()
      await calendar.read('caption').should.equal('February 2026')
      await calendar.previous()
      await calendar.previous()
      await calendar.read('canGoPrevious').should.be.false()
      // days before the start are hidden
      await calendar.read('isHidden', '2025-11-30').should.be.true()
      await a11yAudit()
    })

    test('@numberOfMonths shows months side by side; @pagedNavigation moves by all of them', async function () {
      await render(
        <template>
          <Calendar
            @mode="range"
            @today={{TODAY}}
            @numberOfMonths={{2}}
            @pagedNavigation={{true}}
          />
        </template>,
      )
      const calendar = new CalendarView()
      await calendar.attributeOf('element', 'data-multiple-months').should.equal('true')
      await calendar.read('captions').should.eql(['January 2026', 'February 2026'])
      // February 1 in its own month
      await the(calendar.isOutside('2026-02-01') === false).should.be.true()
      await calendar.next()
      await calendar.read('captions').should.eql(['March 2026', 'April 2026'])
      await a11yAudit()
    })

    test('the dropdown caption picks a month and a year, a hundred years back by default', async function () {
      const months: string[] = []
      const record = (month: Date) => months.push(isoDate(month))
      await render(
        <template>
          <Calendar
            @mode="single"
            @today={{TODAY}}
            @captionLayout="dropdown"
            @onMonthChange={{record}}
          />
        </template>,
      )
      const calendar = new CalendarView()
      await the(calendar.monthOptions()).should.have.length(12)
      // shadcn's short month names
      await the(calendar.monthOptions()[0]).should.equal('Jan')
      await the(calendar.yearOptions()[0]).should.equal('1926')
      await the(calendar.yearOptions().at(-1)).should.equal('2026')
      await calendar
        .attributeOf(calendar.monthDropdown(), 'aria-label')
        .should.equal('Choose the Month')
      await the(calendar.monthDropdown()!.value).should.equal('0')
      await calendar
        .attributeOf(calendar.yearDropdown(), 'aria-label')
        .should.equal('Choose the Year')
      await the(calendar.yearDropdown()!.value).should.equal('2026')
      await calendar.textOf('dropdownCaption').should.equal('Jan')
      await calendar.chooseMonth('Mar')
      // the live region reads the new month
      await calendar.read('caption').should.equal('March 2026')
      await calendar.chooseYear(1990)
      await calendar.read('caption').should.equal('March 1990')
      await the(months).should.eql(['2026-03-01', '1990-03-01'])
      // the select is invisible
      await the(getComputedStyle(calendar.monthDropdown()!).opacity).should.equal('0')
      await a11yAudit()
    })

    test('@captionLayout="dropdown-months" shows the year as text', async function () {
      await render(
        <template>
          <Calendar @mode="single" @today={{TODAY}} @captionLayout="dropdown-months" />
        </template>,
      )
      const calendar = new CalendarView()
      await calendar.read('monthDropdown').should.not.equal(null)
      await calendar.read('yearDropdown').should.equal(null)
      await calendar.textOf('dropdowns').should.include('2026')
      await a11yAudit()
    })
  })

  module('keyboard', function () {
    test('one day is in the tab order: the selected day, else today', async function () {
      await render(
        <template>
          <button type="button" data-test-before>Before</button>
          <Calendar @mode="single" @today={{TODAY}} @defaultValue={{day "2026-01-20"}} />
        </template>,
      )
      const calendar = new CalendarView()
      await calendar.read('tabStop').should.equal('2026-01-20')
      await new FixtureHarness('before').locate().click()
      await tab() // the previous button
      await tab() // the next button
      await tab()
      await calendar.read('focusedDay').should.equal('2026-01-20')
      await a11yAudit()
    })

    test("the arrow keys, Page Up and Down, Home and End move focus by APG's date grid", async function () {
      await render(<template><Calendar @mode="single" @today={{TODAY}} /></template>)
      const calendar = new CalendarView()
      // today
      await calendar.read('tabStop').should.equal('2026-01-15')
      await calendar.focus('2026-01-15')
      await calendar.press('ArrowRight')
      await calendar.read('focusedDay').should.equal('2026-01-16')
      // the tab stop follows focus
      await calendar.read('tabStop').should.equal('2026-01-16')
      await calendar.press('ArrowDown')
      await calendar.read('focusedDay').should.equal('2026-01-23')
      await calendar.press('ArrowLeft')
      await calendar.press('ArrowUp')
      await calendar.read('focusedDay').should.equal('2026-01-15')
      await calendar.press('Home')
      // the start of the week
      await calendar.read('focusedDay').should.equal('2026-01-11')
      await calendar.press('End')
      await calendar.read('focusedDay').should.equal('2026-01-17')
      await calendar.press('PageDown')
      // a month on, and the month shown with it
      await calendar.read('focusedDay').should.equal('2026-02-17')
      await calendar.read('caption').should.equal('February 2026')
      await calendar.press('PageUp', { shiftKey: true })
      // Shift: a year
      await calendar.read('focusedDay').should.equal('2025-02-17')
      await calendar.press('ArrowRight', { shiftKey: true })
      // Shift with an arrow: a month
      await calendar.read('focusedDay').should.equal('2025-03-17')
      await calendar.press('ArrowDown', { shiftKey: true })
      await calendar.read('focusedDay').should.equal('2026-03-17')
      await a11yAudit()
    })

    test('moving across a month edge shows that month, and Enter selects', async function () {
      await render(<template><Calendar @mode="single" @today={{TODAY}} /></template>)
      const calendar = new CalendarView()
      await calendar.focus('2026-01-31')
      await calendar.press('ArrowRight')
      await calendar.read('caption').should.equal('February 2026')
      await calendar.read('focusedDay').should.equal('2026-02-01')
      calendar.button('2026-02-01').click() // Enter or Space on a button is a click
      await settled()
      await calendar.read('selectedDays').should.eql(['2026-02-01'])
      await a11yAudit()
    })

    test('the keys skip disabled days', async function () {
      const disabled = [day('2026-01-16'), day('2026-01-17')]
      await render(
        <template><Calendar @mode="single" @today={{TODAY}} @disabled={{disabled}} /></template>,
      )
      const calendar = new CalendarView()
      await calendar.focus('2026-01-15')
      await calendar.press('ArrowRight')
      await calendar.read('focusedDay').should.equal('2026-01-18')
      await a11yAudit()
    })

    test('focus leaving and coming back returns to the last day focused', async function () {
      await render(
        <template>
          <Calendar @mode="single" @today={{TODAY}} />
          <button type="button">After</button>
        </template>,
      )
      const calendar = new CalendarView()
      await calendar.focus('2026-01-15')
      await calendar.press('ArrowDown')
      await tab()
      await calendar.read('focusedDay').should.equal(null)
      await calendar.read('tabStop').should.equal('2026-01-22')
      await tab({ shift: true })
      await calendar.read('focusedDay').should.equal('2026-01-22')
      await a11yAudit()
    })

    test('@autoFocus focuses the tab stop as it renders', async function () {
      await render(
        <template><Calendar @mode="single" @today={{TODAY}} @autoFocus={{true}} /></template>,
      )
      await the(new CalendarView().focusedDay).should.equal('2026-01-15')
      await a11yAudit()
    })

    test('a modifier that moves focus off a day does not come to depend on the days', async function () {
      // A form field can focus its control from a modifier each time the field changes.
      // Formwright's inline fields do this. Focus then leaves the day in that modifier, and the
      // blur listener of the day runs while Ember records what the modifier reads. The listener
      // must read nothing of the days. Each render makes new days, so the modifier would run
      // again at each render. Ember's development build also asserts that the render changed a
      // value that the modifier read.
      class Field {
        @tracked version = 0
        runs = 0
      }
      const field = new Field()
      const changes = new Changes()
      const pick = (value: CalendarValue) => {
        changes.record(value)
        field.version += 1
      }
      const focusControl = modifier((element: HTMLElement, [_version]: [number]) => {
        field.runs += 1
        // The control is the first child of the element.
        ;(element.firstElementChild as HTMLElement | null)?.focus()
      })
      await render(
        <template>
          <div {{focusControl field.version}}>
            <button type="button" data-control>Control</button>
            <Calendar
              @mode="single"
              @today={{TODAY}}
              @value={{changes.value}}
              @onValueChange={{pick}}
            />
          </div>
        </template>,
      )
      const calendar = new CalendarView()
      await the(field.runs).should.equal(1)
      await calendar.select('2026-01-20')
      await the(isos(changes.value)).should.equal('2026-01-20')
      // the pick runs the modifier, which takes focus
      await the(field.runs).should.equal(2)
      await calendar.focus('2026-01-20')
      await calendar.press('ArrowRight')
      await calendar.read('focusedDay').should.equal('2026-01-21')
      // a render of the calendar alone does not run it
      await the(field.runs).should.equal(2)
      await a11yAudit()
    })
  })

  module('right to left', function () {
    test('the arrow keys flip, and the chevrons turn', async function () {
      await render(
        <template>
          <DirectionProvider @dir="rtl"><Calendar
              @mode="single"
              @today={{TODAY}}
            /></DirectionProvider>
        </template>,
      )
      const calendar = new CalendarView()
      await calendar.focus('2026-01-15')
      await calendar.press('ArrowLeft')
      // left is later, right to left
      await calendar.read('focusedDay').should.equal('2026-01-16')
      await calendar.press('ArrowRight')
      await calendar.read('focusedDay').should.equal('2026-01-15')
      await calendar.styleOf('nextChevron', 'rotate').should.equal('180deg')
      const prev = calendar.previousButton.getBoundingClientRect()
      const next = calendar.nextButton.getBoundingClientRect()
      // the previous button is on the right
      await the(prev.left > next.left).should.be.true()
      const first = calendar.cell('2026-01-11').getBoundingClientRect()
      const second = calendar.cell('2026-01-12').getBoundingClientRect()
      // the week runs from the right
      await the(first.left > second.left).should.be.true()
      await a11yAudit()
    })

    test("a range's start reaches toward its end: leftward, right to left", async function () {
      const range = { from: day('2026-01-12'), to: day('2026-01-14') }
      await render(
        <template>
          <Calendar @mode="range" @dir="rtl" @today={{TODAY}} @defaultValue={{range}} />
        </template>,
      )
      const calendar = new CalendarView()
      const start = getComputedStyle(calendar.cell('2026-01-12'), '::after')
      // after:end-0: the left, right to left
      await the(start.left).should.equal('0px')
      const end = getComputedStyle(calendar.cell('2026-01-14'), '::after')
      // after:start-0: the right
      await the(end.right).should.equal('0px')
      await a11yAudit()
    })
  })

  module('locale', function () {
    test('@locale names the months and days, and starts the week where the locale does', async function () {
      await render(<template><Calendar @mode="single" @today={{TODAY}} @locale="es" /></template>)
      const calendar = new CalendarView()
      await calendar.read('caption').should.equal('enero de 2026')
      // Monday first
      await the(calendar.weekdayLabels[0]).should.equal('lunes')
      await the(calendar.cells[0]!.getAttribute('data-day')).should.equal('2025-12-29')
      await a11yAudit()
    })

    test('@weekStartsOn overrides the locale', async function () {
      await render(
        <template><Calendar @mode="single" @today={{TODAY}} @weekStartsOn={{1}} /></template>,
      )
      await the(new CalendarView().weekdays[0]).should.equal('Mo')
      await a11yAudit()
    })

    test('@calendar and @numerals show another calendar: Persian, in Persian digits', async function () {
      const today = day('2025-06-12')
      await render(
        <template>
          <Calendar
            @mode="single"
            @today={{today}}
            @locale="fa-IR"
            @calendar="persian"
            @numerals="arabext"
            @dir="rtl"
          />
        </template>,
      )
      const calendar = new CalendarView()
      // the month starts on 1 Khordad
      await the(calendar.months[0]).should.equal('2025-05-22')
      await calendar.read('dayText', '2025-05-22').should.equal('۱')
      await the(calendar.caption.includes('خرداد')).should.be.true()
      // Saturday first
      await the(calendar.weekdayLabels[0]).should.equal('شنبه')
      await calendar.next()
      // 1 Tir
      await the(calendar.months[0]).should.equal('2025-06-22')
      await a11yAudit()
    })

    test('@labels and @formatters replace the words', async function () {
      const labels = { labelNext: () => 'Next month', labelPrevious: () => 'Last month' }
      const formatters = { formatCaption: (month: Date) => `Month ${month.getMonth() + 1}` }
      await render(
        <template>
          <Calendar @mode="single" @today={{TODAY}} @labels={{labels}} @formatters={{formatters}} />
        </template>,
      )
      const calendar = new CalendarView()
      await calendar.attributeOf('nextButton', 'aria-label').should.equal('Next month')
      await calendar.attributeOf('previousButton', 'aria-label').should.equal('Last month')
      await calendar.read('caption').should.equal('Month 1')
      await a11yAudit()
    })
  })

  test('@showWeekNumber adds a column of week numbers', async function () {
    await render(
      <template><Calendar @mode="single" @today={{TODAY}} @showWeekNumber={{true}} /></template>,
    )
    const calendar = new CalendarView()
    await calendar.attributeOf('element', 'data-week-numbers').should.equal('true')
    await calendar.read('weekNumbers').should.eql(['01', '02', '03', '04', '05'])
    await calendar
      .attributeOf(calendar.parts('week-number')[0] ?? null, 'role')
      .should.equal('rowheader')
    await calendar
      .attributeOf(calendar.parts('week-number')[0] ?? null, 'aria-label')
      .should.equal('Week 1')
    await a11yAudit()
  })

  test('@fixedWeeks always shows six weeks; @showOutsideDays={{false}} hides the rest', async function () {
    await render(
      <template>
        <Calendar @mode="single" @today={{TODAY}} @fixedWeeks={{true}} @name="fixed" />
        <Calendar @mode="single" @today={{TODAY}} @showOutsideDays={{false}} @name="inside" />
      </template>,
    )
    await the(new CalendarView('fixed').cells).should.have.length(42)
    const inside = new CalendarView('inside')
    await inside.read('isHidden', '2025-12-28').should.be.true()
    await inside.read('buttonIn', '2025-12-28').should.be.null()
    await a11yAudit({ rules: { 'landmark-unique': { enabled: false } } })
  })

  test('a <:day> block draws what each day shows', async function () {
    // The button's name starts with the text it shows, as WCAG 2.5.3 asks.
    const labels = {
      labelDayButton: (date: Date) => `${date.getDate()} $100, ${date.toDateString()}`,
    }
    await render(
      <template>
        <Calendar @mode="single" @today={{TODAY}} @labels={{labels}}>
          <:day as |d|>{{d.label}} <span>{{if d.outside "" "$100"}}</span></:day>
        </Calendar>
      </template>,
    )
    const calendar = new CalendarView()
    await calendar.read('dayText', '2026-01-12').should.equal('12 $100')
    await calendar.read('dayLabel', '2026-01-12').should.equal('12 $100, Mon Jan 12 2026')
    const price = calendar.spanIn('2026-01-12')
    // [&>span]:text-xs
    await calendar.styleOf(price, 'font-size').should.equal('12px')
    await calendar.styleOf(price, 'opacity').should.equal('0.7')
    await a11yAudit()
  })

  test('inside a card, its background is the card’s', async function () {
    await render(
      <template>
        <Card as |c|><c.Content><Calendar @mode="single" @today={{TODAY}} /></c.Content></Card>
      </template>,
    )
    const calendar = new CalendarView()
    await calendar.styleOf('element', 'background-color').should.equal('rgba(0, 0, 0, 0)')
    await the(px(getComputedStyle(calendar.element).paddingTop) > 0).should.be.true()
    await a11yAudit()
  })
})
