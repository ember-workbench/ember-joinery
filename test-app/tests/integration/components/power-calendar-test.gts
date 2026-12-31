import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { array } from '@ember/helper'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { tab, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import {
  PowerCalendar,
  PowerCalendarMultiple,
  PowerCalendarRange,
  nativeDateLibrary,
  parseDate,
  toDate,
  toIsoDate,
  type DateRange,
} from '@ember-joinery/power-calendar'
import { PowerCalendarHarness } from '@ember-joinery/power-calendar/test-support'
import { CalendarHarness } from 'test-app/tests/helpers/harnesses/components/power-calendar'

/** What a test changes between renders, and what the calendar sent. */
class State {
  @tracked value: Date | undefined = undefined
  @tracked range: DateRange | undefined = undefined
  @tracked days: Date[] = []
  @tracked center: Date | undefined = new Date(2026, 2, 1)
  @tracked disabled = false
  sent: unknown[] = []
  record = (value: unknown) => {
    this.sent.push(value)
  }
  keep = (value: Date | undefined) => {
    this.sent.push(value)
    this.value = value
  }
  keepRange = (range: DateRange) => {
    this.sent.push(range)
    this.range = range
  }
  keepDays = (days: Date[]) => {
    this.sent.push(days)
    this.days = days
  }
  keepCenter = (center: Date) => {
    this.sent.push(center)
    this.center = center
  }
}

const iso = (value: unknown) =>
  value instanceof Date ? toIsoDate(value) : value === undefined ? undefined : String(value)
const isoRange = (range: unknown) => {
  const { from, to } = (range ?? {}) as DateRange
  return { from: iso(from), to: iso(to) }
}

const MARCH_4 = new Date(2026, 2, 4)
const MARCH_1 = new Date(2026, 2, 1)

module('Integration | components | power-calendar', function (hooks) {
  setupRenderingTest(hooks)

  test("it renders shadcn's Calendar on ember-power-calendar", async function () {
    await render(
      <template>
        <PowerCalendar
          @name="due"
          @defaultValue={{MARCH_4}}
          @locale="en-US"
          class="rounded-lg border custom"
        />
      </template>,
    )
    const calendar = new CalendarHarness('due')

    // each style sheet's Calendar rule applies
    await calendar.classesOf('element').should.include('jn-calendar')
    await calendar.classesOf('element').should.include('jn-power-calendar')
    await calendar.classesOf('element').should.include('group/calendar')
    // it is ember-power-calendar's root
    await calendar.classesOf('element').should.include('ember-power-calendar')
    // ...attributes adds a class
    await calendar.classesOf('element').should.include('custom')
    await calendar.attributeOf('element', 'data-slot').should.equal('calendar')
    await calendar.attributeOf('element', 'data-test-jn').should.equal('power-calendar')
    await calendar.attributeOf('element', 'data-test-jn-name').should.equal('due')
    await calendar.attributeOf('element', 'role').should.equal('group')
    await calendar.attributeOf('element', 'aria-label').should.equal('Choose date')
    await calendar.read('kind').should.equal('single')
    await calendar.read('label').should.equal('Choose date')
    await calendar.read('month').should.equal('March 2026')
    await calendar.read('shownMonth').should.equal('2026-03')
    await calendar.read('weekdays').should.eql(['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'])
    await calendar
      .read('weekdayNames')
      .should.eql(['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'])
    await calendar.read('days').should.have.length(31)
    await calendar.read('selected').should.eql(['2026-03-04'])

    const caption = calendar.part('caption')
    await calendar.attributeOf('grid', 'role').should.equal('grid')
    await calendar.attributeOf('grid', 'aria-labelledby').should.equal(caption.id)
    await calendar.attributeOf('grid', 'aria-multiselectable').should.be.null()
    await calendar.attributeOf('grid', 'data-slot').should.equal('calendar-grid')
    await calendar.attributeOf(caption, 'aria-live').should.equal('polite')

    const day = calendar.day('2026-03-04')!
    await calendar.tagNameOf(day).should.equal('button')
    await calendar.attributeOf(day, 'type').should.equal('button')
    await calendar.attributeOf(day, 'role').should.equal('gridcell')
    await calendar.attributeOf(day, 'aria-selected').should.equal('true')
    await calendar.attributeOf(day, 'aria-label').should.equal('Wednesday, March 4, 2026')
    await calendar.attributeOf(day, 'data-selected-single').should.equal('true')
    await calendar.attributeOf(day, 'data-test-jn-value').should.equal('2026-03-04')
    await calendar.classesOf(day).should.include('jn-button')
    await calendar.classesOf(day).should.include('jn-button-variant-ghost')
    await calendar.classesOf(day).should.include('jn-button-size-icon')
    await calendar.classesOf(day).should.include('jn-power-calendar-day-button')
    await calendar.textOf(day).should.equal('4')
    await calendar.attributeOf(day.parentElement, 'data-selected').should.equal('true')
    await calendar.read('dayLabel', '2026-03-05').should.equal('Thursday, March 5, 2026')
    await calendar.attributeOf(calendar.day('2026-03-05'), 'aria-selected').should.equal('false')

    // The days around the month fill its first and last weeks, muted.
    const outside = calendar.anyDay('2026-04-01')!
    await calendar.attributeOf(outside.parentElement, 'data-outside').should.equal('true')
    // day() reads the month shown only
    await calendar.read('day', '2026-04-01').should.be.null()

    await calendar.attributeOf('previousButton', 'aria-label').should.equal('Previous month')
    await calendar.attributeOf('nextButton', 'aria-label').should.equal('Next month')
    await calendar.classesOf('previousButton').should.include('jn-button-variant-ghost')
    await calendar.classesOf('previousChevron').should.include('jn-rtl-flip')
    await a11yAudit()
  })

  test("the style sheets draw it: Nova's cell size, padding and a filled chosen day", async function () {
    await render(
      <template><PowerCalendar @name="due" @defaultValue={{MARCH_4}} @locale="en-US" /></template>,
    )
    const calendar = new CalendarHarness('due')
    // Nova's p-2
    await calendar.styleOf('element', 'padding-top').should.equal('8px')
    const day = calendar.day('2026-03-05')!
    // Nova's --cell-size, 1.75rem
    await the(day.offsetWidth).should.equal(28)
    await the(day.offsetHeight).should.equal(28)
    const chosen = calendar.day('2026-03-04')
    const plain = await calendar.styleOf(day, 'background-color')
    // the chosen day is filled
    await calendar.styleOf(chosen, 'background-color').should.not.equal(plain)
    // in --primary-foreground
    await calendar.styleOf(chosen, 'color').should.not.equal(await calendar.styleOf(day, 'color'))
    // the nav buttons are a cell wide
    await the(calendar.previousButton.offsetWidth).should.equal(28)
    const weekday = calendar.parts('weekday')[0]!
    await calendar.styleOf(weekday, 'text-align').should.equal('center')
    // text-[0.8rem]
    await calendar.styleOf(weekday, 'font-size').should.equal('12.8px')
    await a11yAudit()
  })

  test('today keeps its foreground color in an adjacent month', async function () {
    const today = new Date(2026, 11, 31)
    const clock = this.owner.lookup('service:power-calendar') as { date: Date | null }
    clock.date = today

    await render(
      <template><PowerCalendar @name="today" @defaultCenter={{today}} @locale="en-US" /></template>,
    )

    const calendar = new PowerCalendarHarness('today')
    const id = toIsoDate(today)
    const foreground = await calendar.styleOf(calendar.day(id), 'color')
    await calendar.nextMonth()

    const day = calendar.anyDay(id)!
    await calendar.attributeOf(day.parentElement, 'data-outside').should.equal('true')
    await calendar.attributeOf(day, 'aria-current').should.equal('date')
    await calendar.styleOf(day, 'color').should.equal(foreground)
    await a11yAudit()
  })

  test('uncontrolled, it keeps the day chosen; the chosen day pressed again clears it', async function () {
    const state = new State()
    await render(
      <template>
        <PowerCalendar
          @name="due"
          @defaultValue={{MARCH_4}}
          @onValueChange={{state.record}}
          @locale="en-US"
        />
      </template>,
    )
    const calendar = new CalendarHarness('due')
    await calendar.select('2026-03-10')
    await calendar.read('selected').should.eql(['2026-03-10'])
    await calendar.select('2026-03-10')
    // pressing it again clears it, as upstream does
    await calendar.read('selected').should.eql([])
    await the(state.sent.map(iso)).should.eql(['2026-03-10', undefined])
    await a11yAudit()
  })

  test('@required keeps the chosen day when it is pressed again', async function () {
    const state = new State()
    await render(
      <template>
        <PowerCalendar
          @name="due"
          @defaultValue={{MARCH_4}}
          @required={{true}}
          @onValueChange={{state.record}}
        />
      </template>,
    )
    const calendar = new CalendarHarness('due')
    await calendar.select('2026-03-04')
    await calendar.read('selected').should.eql(['2026-03-04'])
    await the(state.sent.map(iso)).should.eql(['2026-03-04'])
    await a11yAudit()
  })

  test('controlled, it shows @value and asks for each change', async function () {
    const state = new State()
    state.value = MARCH_4
    await render(
      <template>
        <PowerCalendar @name="due" @value={{state.value}} @onValueChange={{state.record}} />
      </template>,
    )
    const calendar = new CalendarHarness('due')
    await calendar.select('2026-03-12')
    await the(state.sent.map(iso)).should.eql(['2026-03-12'])
    // it waits for @value
    await calendar.read('selected').should.eql(['2026-03-04'])
    state.value = new Date(2026, 2, 20)
    await rerender()
    await calendar.read('selected').should.eql(['2026-03-20'])
    await a11yAudit()
  })

  test('@value works while empty: undefined is controlled too', async function () {
    const state = new State()
    await render(
      <template>
        <PowerCalendar
          @name="due"
          @value={{state.value}}
          @onValueChange={{state.keep}}
          @defaultCenter={{MARCH_1}}
        />
      </template>,
    )
    const calendar = new CalendarHarness('due')
    await calendar.read('selected').should.eql([])
    await calendar.select('2026-03-12')
    await the(iso(state.value)).should.equal('2026-03-12')
    await calendar.read('selected').should.eql(['2026-03-12'])
    await a11yAudit()
  })

  test('it opens on the chosen month, else @defaultCenter, else today, and pages with its nav', async function () {
    const state = new State()
    await render(
      <template>
        <PowerCalendar @name="chosen" @defaultValue={{MARCH_4}} @locale="en-US" />
        <PowerCalendar
          @name="centered"
          @defaultCenter={{MARCH_1}}
          @onCenterChange={{state.record}}
          @locale="en-US"
        />
        <PowerCalendar @name="today" @locale="en-US" />
      </template>,
    )
    await the(new CalendarHarness('chosen').month).should.equal('March 2026')
    const centered = new CalendarHarness('centered')
    await centered.read('month').should.equal('March 2026')
    const today = new CalendarHarness('today')
    await today.read('shownMonth').should.equal(toIsoDate(new Date()).slice(0, 7))
    // today is aria-current="date"
    await today.read('today').should.equal(toIsoDate(new Date()))
    await today.attributeOf(today.day(today.today!), 'aria-current').should.equal('date')
    await today
      .attributeOf(today.day(today.today!)!.parentElement, 'data-today')
      .should.equal('true')

    await centered.nextMonth()
    await centered.read('month').should.equal('April 2026')
    await centered.previousMonth()
    await centered.previousMonth()
    await centered.read('month').should.equal('February 2026')
    await the(state.sent.map(date => iso(date)!.slice(0, 7))).should.eql([
      '2026-04',
      '2026-03',
      '2026-02',
    ])
    await a11yAudit()
  })

  test('@center controls the month shown', async function () {
    const state = new State()
    await render(
      <template>
        <PowerCalendar @name="due" @center={{state.center}} @onCenterChange={{state.record}} />
      </template>,
    )
    const calendar = new CalendarHarness('due')
    await calendar.read('shownMonth').should.equal('2026-03')
    await calendar.nextMonth()
    // it waits for @center
    await calendar.read('shownMonth').should.equal('2026-03')
    await the(iso(state.sent[0])!.slice(0, 7)).should.equal('2026-04')
    state.center = new Date(2026, 6, 1)
    await rerender()
    await calendar.read('shownMonth').should.equal('2026-07')
    await a11yAudit()
  })

  test('@minDate, @maxDate and @disabledDates keep days from being chosen', async function () {
    const weekend = ['Sat', 'Sun', '2026-03-18']
    await render(
      <template>
        <PowerCalendar
          @name="due"
          @defaultCenter={{MARCH_1}}
          @minDate="2026-03-03"
          @maxDate={{(newDate 2026 4 20)}}
          @disabledDates={{weekend}}
        />
      </template>,
    )
    const calendar = new CalendarHarness('due')
    // before @minDate
    await calendar.read('isDayDisabled', '2026-03-02').should.be.true()
    await calendar.read('isDayDisabled', '2026-03-03').should.be.false()
    // a Saturday
    await calendar.read('isDayDisabled', '2026-03-07').should.be.true()
    // a Sunday
    await calendar.read('isDayDisabled', '2026-03-08').should.be.true()
    // an ISO date
    await calendar.read('isDayDisabled', '2026-03-18').should.be.true()
    await calendar
      .attributeOf(calendar.day('2026-03-18')!.parentElement, 'data-disabled')
      .should.equal('true')
    // @minDate's month comes first
    await calendar.read('isPreviousDisabled').should.be.true()
    await calendar.attributeOf('previousButton', 'aria-disabled').should.equal('true')
    await calendar.previousMonth()
    // an aria-disabled nav button does nothing
    await calendar.read('shownMonth').should.equal('2026-03')

    await calendar.nextMonth()
    await calendar.read('shownMonth').should.equal('2026-04')
    // after @maxDate
    await calendar.read('isDayDisabled', '2026-04-21').should.be.true()
    await calendar.read('isDayDisabled', '2026-04-20').should.be.false()
    await calendar.read('isNextDisabled').should.be.true()
    await a11yAudit()
  })

  test('@disabled lets no day be chosen, and the months still page', async function () {
    const state = new State()
    state.disabled = true
    await render(
      <template>
        <PowerCalendar
          @name="due"
          @disabled={{state.disabled}}
          @defaultCenter={{MARCH_1}}
          @onValueChange={{state.record}}
        />
      </template>,
    )
    const calendar = new CalendarHarness('due')
    await calendar.attributeOf('element', 'data-disabled').should.equal('true')
    await the(calendar.days.every(day => calendar.isDayDisabled(day))).should.be.true()
    await calendar.read('tabStop').should.be.undefined()
    await calendar.nextMonth()
    await calendar.read('shownMonth').should.equal('2026-04')
    state.disabled = false
    await rerender()
    await calendar.select('2026-04-02')
    await the(state.sent.map(iso)).should.eql(['2026-04-02'])
    await a11yAudit()
  })

  test('Tab lands on the chosen day, else today, else the first day of the month', async function () {
    const firstEnabled = ['2026-03-01', '2026-03-02']
    await render(
      <template>
        <button type="button" data-test-before>Before</button>
        <PowerCalendar @name="chosen" @defaultValue={{MARCH_4}} />
        <PowerCalendar @name="today" />
        <PowerCalendar @name="first" @defaultCenter={{MARCH_1}} @disabledDates={{firstEnabled}} />
      </template>,
    )
    const chosen = new CalendarHarness('chosen')
    await chosen.read('tabStop').should.equal('2026-03-04')
    await the(new CalendarHarness('today').tabStop).should.equal(toIsoDate(new Date()))
    // the month's first day that can be chosen
    await the(new CalendarHarness('first').tabStop).should.equal('2026-03-03')
    // one tab stop
    await the(
      chosen.parts('day').filter(day => day.getAttribute('tabindex') === '0').length,
    ).should.equal(1)

    await new FixtureHarness('before').locate().click()
    await tab()
    await chosen.isFocusedAt('previousButton').should.be.true()
    await tab()
    await tab()
    // then the grid, on its tab stop
    await chosen.read('focusedDay').should.equal('2026-03-04')
    await a11yAudit()
  })

  test("the arrow keys, Home, End, Page Up and Page Down move as WAI-ARIA's grid", async function () {
    await render(
      <template><PowerCalendar @name="due" @defaultValue={{MARCH_4}} @locale="en-US" /></template>,
    )
    const calendar = new CalendarHarness('due')
    await calendar.focusDay('2026-03-04')

    // it handles the key
    await the(await calendar.pressKey('ArrowRight')).should.be.true()
    await calendar.read('focusedDay').should.equal('2026-03-05')
    // the tab stop follows focus
    await calendar.read('tabStop').should.equal('2026-03-05')
    await calendar.pressKey('ArrowLeft')
    await calendar.pressKey('ArrowLeft')
    await calendar.read('focusedDay').should.equal('2026-03-03')
    await calendar.pressKey('ArrowDown')
    await calendar.read('focusedDay').should.equal('2026-03-10')
    await calendar.pressKey('ArrowUp')
    await calendar.read('focusedDay').should.equal('2026-03-03')
    await calendar.pressKey('Home')
    // the week's first day, Sunday in en-US
    await calendar.read('focusedDay').should.equal('2026-03-01')
    await calendar.pressKey('End')
    await calendar.read('focusedDay').should.equal('2026-03-07')

    await calendar.pressKey('PageDown')
    await calendar.read('month').should.equal('April 2026')
    // the same day of the next month
    await calendar.read('focusedDay').should.equal('2026-04-07')
    await calendar.pressKey('PageUp')
    await calendar.pressKey('PageUp')
    await calendar.read('focusedDay').should.equal('2026-02-07')
    await calendar.pressKey('PageDown', { shiftKey: true })
    // with Shift, a year
    await calendar.read('month').should.equal('February 2027')
    await calendar.read('focusedDay').should.equal('2027-02-07')

    // Past the month's end, the next month comes into view.
    await calendar.focusDay('2027-02-27')
    await calendar.pressKey('ArrowDown')
    await calendar.read('month').should.equal('March 2027')
    await calendar.read('focusedDay').should.equal('2027-03-06')
    await a11yAudit()
  })

  test('the keyboard passes over days that cannot be chosen', async function () {
    const blocked = ['2026-03-05', '2026-03-06', '2026-03-11']
    await render(
      <template>
        <PowerCalendar
          @name="due"
          @defaultValue={{MARCH_4}}
          @disabledDates={{blocked}}
          @maxDate="2026-03-31"
        />
      </template>,
    )
    const calendar = new CalendarHarness('due')
    await calendar.focusDay('2026-03-04')
    await calendar.pressKey('ArrowRight')
    await calendar.read('focusedDay').should.equal('2026-03-07')
    await calendar.focusDay('2026-03-04')
    await calendar.pressKey('ArrowDown')
    // a week on from the 11th, too
    await calendar.read('focusedDay').should.equal('2026-03-18')
    await calendar.focusDay('2026-03-30')
    await calendar.pressKey('ArrowDown')
    // nothing past @maxDate: focus stays
    await calendar.read('focusedDay').should.equal('2026-03-30')
    await calendar.read('month').should.equal('March 2026')
    await a11yAudit()
  })

  test('right to left, the arrow keys flip, and the nav and chevrons mirror', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <PowerCalendar @name="due" @defaultValue={{MARCH_4}} @locale="ar" />
        </DirectionProvider>
      </template>,
    )
    const calendar = new CalendarHarness('due')
    await calendar.focusDay('2026-03-04')
    await calendar.pressKey('ArrowLeft')
    // left is forward, right to left
    await calendar.read('focusedDay').should.equal('2026-03-05')
    await calendar.pressKey('ArrowRight')
    await calendar.read('focusedDay').should.equal('2026-03-04')

    const next = await calendar.boxOf('nextButton')
    // the previous month is on the right
    await the((await calendar.boxOf('previousButton')).left).should.be.above(next.left)
    // its chevron points right
    await calendar.styleOf('previousChevron', 'rotate').should.equal('180deg')
    const days = calendar.weekDays(1)
    const last = await calendar.boxOf(days[6]!)
    // the week runs right to left
    await the((await calendar.boxOf(days[0]!)).left).should.be.above(last.left)
    await the(calendar.month.length > 0).should.be.true()
    // the caption is in the locale
    await calendar.read('month').should.not.equal('March 2026')
    await a11yAudit()
  })

  test('@locale, @startOfWeek, @weekdayFormat and @showDaysAround', async function () {
    await render(
      <template>
        <PowerCalendar @name="fr" @defaultValue={{MARCH_4}} @locale="fr-FR" />
        <PowerCalendar
          @name="monday"
          @defaultValue={{MARCH_4}}
          @locale="en-US"
          @startOfWeek={{1}}
          @weekdayFormat="min"
          @showDaysAround={{false}}
        />
      </template>,
    )
    const fr = new CalendarHarness('fr')
    await fr.read('month').should.equal('mars 2026')
    await fr.read('dayLabel', '2026-03-04').should.equal('mercredi 4 mars 2026')
    // France's week starts on Monday
    await the(fr.weekdayNames[0]).should.equal('lundi')

    const monday = new CalendarHarness('monday')
    await monday.read('weekdays').should.eql(['M', 'T', 'W', 'T', 'F', 'S', 'S'])
    await the(monday.weekdayNames[0]).should.equal('Monday')
    // no days around the month
    await monday.styleOf('hiddenCell', 'visibility').should.equal('hidden')
    await monday.read('anyDay', '2026-02-28').should.be.null()
    await a11yAudit()
  })

  test('@label and the nav labels are arguments', async function () {
    await render(
      <template>
        <PowerCalendar
          @name="due"
          @label="Due date"
          @previousMonthLabel="Mois précédent"
          @nextMonthLabel="Mois suivant"
        />
      </template>,
    )
    const calendar = new CalendarHarness('due')
    await calendar.read('label').should.equal('Due date')
    await calendar.attributeOf('previousButton', 'aria-label').should.equal('Mois précédent')
    await calendar.attributeOf('nextButton', 'aria-label').should.equal('Mois suivant')
    await a11yAudit()
  })

  module('PowerCalendarRange', function () {
    test('the first press starts a range, the second ends it, in either order', async function () {
      const state = new State()
      await render(
        <template>
          <PowerCalendarRange
            @name="stay"
            @defaultCenter={{MARCH_1}}
            @onValueChange={{state.record}}
            @locale="en-US"
          />
        </template>,
      )
      const calendar = new CalendarHarness('stay')
      await calendar.read('kind').should.equal('range')
      await calendar.read('label').should.equal('Choose date range')
      await calendar.attributeOf('grid', 'aria-multiselectable').should.equal('true')
      await calendar.attributeOf('element', 'data-test-jn').should.equal('power-calendar-range')

      await calendar.select('2026-03-12')
      await calendar.read('selected').should.eql(['2026-03-12'])
      await calendar
        .attributeOf(calendar.day('2026-03-12'), 'data-range-start')
        .should.equal('true')
      await calendar.select('2026-03-09')
      await calendar
        .read('selected')
        .should.eql(['2026-03-09', '2026-03-10', '2026-03-11', '2026-03-12'])
      await the(state.sent.map(isoRange)).should.eql([
        { from: '2026-03-12', to: undefined },
        { from: '2026-03-09', to: '2026-03-12' },
      ])

      const start = calendar.day('2026-03-09')!
      const middle = calendar.day('2026-03-10')!
      const end = calendar.day('2026-03-12')!
      await calendar.attributeOf(start, 'data-range-start').should.equal('true')
      await calendar.attributeOf(start, 'data-selected-single').should.equal('false')
      await calendar.attributeOf(start.parentElement, 'data-range-start').should.equal('true')
      await calendar.attributeOf(middle, 'data-range-middle').should.equal('true')
      await calendar.attributeOf(middle.parentElement, 'data-range-middle').should.equal('true')
      await calendar.attributeOf(end, 'data-range-end').should.equal('true')
      await calendar.attributeOf(end.parentElement, 'data-range-end').should.equal('true')

      await calendar.select('2026-03-20')
      // a third press starts again
      await calendar.read('selected').should.eql(['2026-03-20'])
      await a11yAudit()
    })

    test('the ends are filled and the days between them shaded, as one band', async function () {
      const range = { from: new Date(2026, 2, 9), to: new Date(2026, 2, 12) }
      await render(<template><PowerCalendarRange @name="stay" @defaultValue={{range}} /></template>)
      const calendar = new CalendarHarness('stay')
      const fill = (date: string) => calendar.styleOf(calendar.day(date), 'background-color')
      const start = await fill('2026-03-09')
      const middle = await fill('2026-03-10')
      // both ends in --primary
      await fill('2026-03-12').should.equal(start)
      await the(start).should.not.equal(middle)
      // the middle in --muted
      await fill('2026-03-13').should.not.equal(middle)
      const startCell = calendar.day('2026-03-09')!.parentElement
      // the start's cell is shaded too, joining the band
      await calendar.styleOf(startCell, 'background-color').should.equal(middle)
      // the middle is square
      await calendar.styleOf(calendar.day('2026-03-10'), 'border-radius').should.equal('0px')
      await a11yAudit()
    })

    test('controlled; @minRange and @maxRange limit the end', async function () {
      const state = new State()
      state.range = { from: new Date(2026, 2, 10), to: undefined }
      await render(
        <template>
          <PowerCalendarRange
            @name="stay"
            @value={{state.range}}
            @onValueChange={{state.keepRange}}
            @minRange={{2}}
            @maxRange={{5}}
          />
        </template>,
      )
      const calendar = new CalendarHarness('stay')
      // too close to the start
      await calendar.read('isDayDisabled', '2026-03-11').should.be.true()
      await calendar.read('isDayDisabled', '2026-03-12').should.be.false()
      await calendar.read('isDayDisabled', '2026-03-15').should.be.false()
      // too far from it
      await calendar.read('isDayDisabled', '2026-03-16').should.be.true()
      await calendar.select('2026-03-14')
      await the(isoRange(state.range)).should.eql({ from: '2026-03-10', to: '2026-03-14' })
      // with both ends, any day starts again
      await calendar.read('isDayDisabled', '2026-03-11').should.be.false()
      await a11yAudit()
    })

    test('@proximitySelection moves the nearer end', async function () {
      const state = new State()
      state.range = { from: new Date(2026, 2, 10), to: new Date(2026, 2, 20) }
      await render(
        <template>
          <PowerCalendarRange
            @name="stay"
            @value={{state.range}}
            @onValueChange={{state.keepRange}}
            @proximitySelection={{true}}
          />
        </template>,
      )
      const calendar = new CalendarHarness('stay')
      await calendar.select('2026-03-18')
      await the(isoRange(state.range)).should.eql({ from: '2026-03-10', to: '2026-03-18' })
      await calendar.select('2026-03-08')
      await the(isoRange(state.range)).should.eql({ from: '2026-03-08', to: '2026-03-18' })
      await a11yAudit()
    })
  })

  module('PowerCalendarMultiple', function () {
    test('each press adds a day or removes one; @maxLength caps them', async function () {
      const state = new State()
      await render(
        <template>
          <PowerCalendarMultiple
            @name="days"
            @value={{state.days}}
            @onValueChange={{state.keepDays}}
            @defaultCenter={{MARCH_1}}
            @maxLength={{2}}
          />
        </template>,
      )
      const calendar = new CalendarHarness('days')
      await calendar.read('kind').should.equal('multiple')
      await calendar.read('label').should.equal('Choose dates')
      await calendar.attributeOf('grid', 'aria-multiselectable').should.equal('true')

      await calendar.selectDays('2026-03-03', '2026-03-12')
      await calendar.read('selected').should.eql(['2026-03-03', '2026-03-12'])
      await the(state.days.map(iso)).should.eql(['2026-03-03', '2026-03-12'])
      await calendar
        .attributeOf(calendar.day('2026-03-12'), 'data-selected-single')
        .should.equal('true')
      // with two chosen, no third
      await calendar.read('isDayDisabled', '2026-03-20').should.be.true()
      // a chosen day can still be removed
      await calendar.read('isDayDisabled', '2026-03-03').should.be.false()

      await calendar.select('2026-03-03')
      await calendar.read('selected').should.eql(['2026-03-12'])
      await calendar.read('isDayDisabled', '2026-03-20').should.be.false()
      await a11yAudit()
    })

    test('uncontrolled, from @defaultValue', async function () {
      const chosen = [new Date(2026, 2, 2), new Date(2026, 2, 9)]
      await render(
        <template><PowerCalendarMultiple @name="days" @defaultValue={{chosen}} /></template>,
      )
      const calendar = new CalendarHarness('days')
      await calendar.read('selected').should.eql(['2026-03-02', '2026-03-09'])
      await calendar.select('2026-03-16')
      await calendar.read('selected').should.eql(['2026-03-02', '2026-03-09', '2026-03-16'])
      await a11yAudit()
    })
  })

  test('the harness finds every kind, and says when a day is missing', async function (assert) {
    await render(
      <template>
        <PowerCalendar @defaultValue={{MARCH_4}} />
        <PowerCalendarRange @defaultCenter={{MARCH_1}} />
        <PowerCalendarMultiple @defaultCenter={{MARCH_1}} />
      </template>,
    )
    const kinds = PowerCalendarHarness.findAll().map(calendar => calendar.kind)
    await the(kinds).should.eql(['single', 'range', 'multiple'])
    const [single] = PowerCalendarHarness.findAll()
    assert.throws(() => single!.isDayDisabled('2026-04-01'), /no day 2026-04-01/)
    await a11yAudit()
  })

  test('a year on from February 29 is February 28, as a month on from January 31 is', async function () {
    const leapDay = new Date(2028, 1, 29)
    await render(<template><PowerCalendar @name="due" @defaultValue={{leapDay}} /></template>)
    const calendar = new CalendarHarness('due')
    await calendar.focusDay('2028-02-29')
    await calendar.pressKey('PageDown', { shiftKey: true })
    await calendar.read('focusedDay').should.equal('2029-02-28')
    await the(iso(nativeDateLibrary.add(leapDay, 4, 'year'))).should.equal('2032-02-29')
  })

  test('toDate and parseDate read no date from a day that the calendar does not have', async function () {
    await the(iso(toDate('2026-02-28'))).should.equal('2026-02-28')
    await the(toDate('2026-02-31')).should.equal(undefined)
    await the(toDate('2026-13-01')).should.equal(undefined)
    await the(toDate('0050-01-01')).should.equal(undefined)
    await the(parseDate('2026-02-31')).should.equal(undefined)
    const missing = ['2/31/2026', '2/29/2026', '4/31/2026', 'February 30, 2026', '2026-2-31']
    for (const text of missing) await the(parseDate(text)).should.equal(undefined)
    await the(iso(parseDate('2/29/2028'))).should.equal('2028-02-29')
    await the(iso(parseDate('5/1/2025 10:31'))).should.equal('2025-05-01')
    await the(iso(parseDate('2025-05-01T10:31:31.31'))).should.equal('2025-05-01')
    await the(iso(parseDate('December 31, 2026'))).should.equal('2026-12-31')
    await the(iso(parseDate('2026-03-04'))).should.equal('2026-03-04')
  })

  /** The date of an instant as a browser in `timeZone` has it. */
  function inZone(instant: string, timeZone: string): Date {
    const date = new Date(instant)
    const fields = { year: 'numeric', month: 'numeric', day: 'numeric', hour: 'numeric' } as const
    const parts = new Intl.DateTimeFormat('en-US', {
      ...fields,
      hourCycle: 'h23',
      timeZone,
    }).formatToParts(date)
    const part = (type: string) => Number(parts.find(p => p.type === type)?.value)
    const [year, month, day] = [part('year'), part('month') - 1, part('day')]
    date.getFullYear = () => year
    date.getMonth = () => month
    date.getDate = () => day
    date.getTimezoneOffset = () => (+date - Date.UTC(year, month, day, part('hour'))) / 60_000
    return date
  }

  test('the clocks going forward or back do not change how many days are between two dates', async function () {
    const DAY = 86_400_000
    // New York: the clocks go forward at 2:00 on March 8.
    const march8 = inZone('2026-03-08T05:00:00Z', 'America/New_York')
    const march9 = inZone('2026-03-09T04:00:00Z', 'America/New_York')
    await the(nativeDateLibrary.diff(march9, march8)).should.equal(DAY)
    await the(nativeDateLibrary.diff(march8, march9)).should.equal(-DAY)
    await the(nativeDateLibrary.diff(march9, march9)).should.equal(0)
  })

  test('a day with no midnight does not change how many days are between two dates', async function () {
    // Where the clocks go forward at midnight, that day starts at 1:00, and so does each later day
    // that the calendar makes from it.
    for (const [timeZone, midnight, after] of [
      ['America/Santiago', '2026-08-30T04:00:00Z', '2026-09-13T04:00:00Z'],
      ['Africa/Cairo', '2026-04-09T22:00:00Z', '2026-04-23T22:00:00Z'],
    ] as const) {
      const start = inZone(midnight, timeZone)
      const end = inZone(after, timeZone)
      await the(nativeDateLibrary.diff(end, start) / 86_400_000).should.equal(14)
      await the(nativeDateLibrary.diff(start, end) / 86_400_000).should.equal(-14)
    }
  })

  test('Home and End pass over days that cannot be chosen, and other keys do nothing', async function () {
    const blocked = ['2026-03-01', '2026-03-06', '2026-03-07']
    await render(
      <template>
        <PowerCalendar
          @name="due"
          @defaultValue={{MARCH_4}}
          @disabledDates={{blocked}}
          @minDate="2026-03-02"
          @locale="en-US"
        />
      </template>,
    )
    const calendar = new CalendarHarness('due')
    await calendar.focusDay('2026-03-04')
    await calendar.pressKey('Home')
    await calendar.read('focusedDay').should.equal('2026-03-02')
    await calendar.pressKey('End')
    await calendar.read('focusedDay').should.equal('2026-03-05')
    // nothing before @minDate: focus stays
    await calendar.pressKey('ArrowUp')
    await calendar.read('focusedDay').should.equal('2026-03-05')
    await calendar.pressKey('PageUp')
    await calendar.read('focusedDay').should.equal('2026-03-05')
    await the(await calendar.pressKey('a')).should.be.false()
    await the(await calendar.pressKey('ArrowLeft', { ctrlKey: true })).should.be.false()
    await calendar.read('focusedDay').should.equal('2026-03-05')
  })

  test('the days list (array helper)', async function () {
    await render(
      <template>
        <PowerCalendar @name="due" @defaultCenter={{MARCH_1}} @disabledDates={{array "Sun"}} />
      </template>,
    )
    await the(new CalendarHarness('due').isDayDisabled('2026-03-01')).should.be.true()
    await a11yAudit()
  })
})

function newDate(year: number, month: number, day: number): Date {
  return new Date(year, month - 1, day)
}
