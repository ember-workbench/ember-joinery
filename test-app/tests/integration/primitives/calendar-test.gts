import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import { modifier } from 'ember-modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  Calendar,
  type CalendarValue,
  addDays,
  addToRange,
  calendarLocale,
  calendarSystem,
  isMatch,
  isoDate,
  parseIsoDate,
  weekInfo,
} from '@ember-joinery/primitives/calendar'
import { the } from '@ember-joinery/test-support'
import { CalendarView } from 'test-app/tests/helpers/harnesses/primitives/calendar'

const day = parseIsoDate

module('Integration | primitives | calendar', function (hooks) {
  setupRenderingTest(hooks)

  module('dates', function () {
    test('days are local midnights, moved by calendar days', async function () {
      const date = day('2026-03-28')
      await the(date.getHours()).should.equal(0)
      await the(isoDate(addDays(date, 3))).should.equal('2026-03-31')
      await the(isoDate(addDays(date, -28))).should.equal('2026-02-28')
      // a year below 100 stays put
      await the(isoDate(day('0099-05-01'))).should.equal('0099-05-01')
    })

    test("the Gregorian system moves by months and years, keeping the day or the month's last", async function () {
      const gregory = calendarSystem('gregory')
      await the(isoDate(gregory.addMonths(day('2026-01-31'), 1))).should.equal('2026-02-28')
      await the(isoDate(gregory.addYears(day('2024-02-29'), 1))).should.equal('2025-02-28')
      await the(gregory.monthsInYear(2026)).should.equal(12)
      await the(gregory.daysInMonth(day('2028-02-10'))).should.equal(29)
      // one Intl does not know
      await the(calendarSystem('nonsense').id).should.equal('gregory')
      // Gregorian months, other years
      await the(calendarSystem('buddhist').id).should.equal('gregory')
    })

    test("a Persian calendar's months come from Intl, with no Jalali library", async function () {
      const persian = calendarSystem('persian')
      // 1 Farvardin 1405 is 21 March 2026; Esfand 1404 has 29 days.
      const nowruz = persian.monthStart(1405, 0)
      await the(isoDate(nowruz)).should.equal('2026-03-21')
      await the(persian.year(nowruz)).should.equal(1405)
      await the(persian.month(nowruz)).should.equal(0)
      await the(persian.daysInMonth(addDays(nowruz, -1))).should.equal(29)
      // 1 Khordad
      await the(isoDate(persian.startOfMonth(day('2025-06-12')))).should.equal('2025-05-22')
      await the(persian.monthsInYear(1404)).should.equal(12)
      // 1 Esfand 1404
      await the(isoDate(persian.addMonths(nowruz, -1))).should.equal('2026-02-20')
      await the(persian.year(persian.addYears(nowruz, -100))).should.equal(1305)
    })

    test('a Hebrew year has 13 months in a leap year', async function () {
      const hebrew = calendarSystem('hebrew')
      // 5784 is a leap year
      await the(hebrew.monthsInYear(5784)).should.equal(13)
      await the(hebrew.monthsInYear(5785)).should.equal(12)
    })

    test("a locale's week comes from Intl", async function () {
      await the(weekInfo('en-US')).should.eql({ firstDay: 0, minimalDays: 1 })
      // Monday
      await the(weekInfo('es').firstDay).should.equal(1)
      // Saturday
      await the(weekInfo('fa-IR').firstDay).should.equal(6)
      await the(weekInfo('de-DE').minimalDays).should.equal(4)
    })

    test('a locale formats in its calendar and numbering system, Gregorian and Latin by default', async function () {
      const arabic = calendarLocale('ar-SA')
      // react-day-picker's default, not Intl's
      await the(arabic.calendar).should.equal('gregory')
      await the(arabic.numerals).should.equal('latn')
      await the(arabic.format(day('2026-01-12'), { day: 'numeric' })).should.equal('12')
      const persian = calendarLocale('fa-IR', 'persian', 'arabext')
      await the(persian.format(day('2026-03-21'), { day: 'numeric' })).should.equal('۱')
      // the tag's own
      await the(calendarLocale('ar-SA-u-nu-arab').numerals).should.equal('arab')
    })

    test("matchers are react-day-picker's", async function () {
      const date = day('2026-01-12') // a Monday
      await the(isMatch(date, true)).should.be.true()
      await the(isMatch(date, day('2026-01-12'))).should.be.true()
      await the(isMatch(date, [day('2026-01-01'), day('2026-01-12')])).should.be.true()
      await the(isMatch(date, { from: day('2026-01-10'), to: day('2026-01-14') })).should.be.true()
      await the(isMatch(date, { before: day('2026-01-13') })).should.be.true()
      // before leaves the day out
      await the(isMatch(date, { before: day('2026-01-12') })).should.be.false()
      await the(isMatch(date, { after: day('2026-01-11') })).should.be.true()
      await the(
        isMatch(date, { after: day('2026-01-10'), before: day('2026-01-14') }),
      ).should.be.true()
      await the(
        isMatch(date, { after: day('2026-01-14'), before: day('2026-01-10') }),
      ).should.be.false()
      await the(isMatch(date, { dayOfWeek: [0, 1] })).should.be.true()
      await the(isMatch(date, (d: Date) => d.getDate() === 12)).should.be.true()
      await the(isMatch(date, undefined)).should.be.false()
    })

    test("a range grows as react-day-picker's addToRange grows it", async function () {
      const a = day('2026-01-10')
      const b = day('2026-01-14')
      const first = addToRange(a, undefined)
      // a first press is a one-day range
      await the(first).should.eql({ from: a, to: a })
      await the(addToRange(b, first)).should.eql({ from: a, to: b })
      await the(addToRange(day('2026-01-05'), { from: a, to: b })).should.eql({
        from: day('2026-01-05'),
        to: b,
      })
      // the same day again empties it
      await the(addToRange(a, { from: a, to: a })).should.equal(undefined)
      // unless required
      await the(addToRange(a, { from: a, to: a }, 0, 0, true)).should.eql({ from: a, to: a })
      // a range past @max starts again
      await the(addToRange(day('2026-01-30'), { from: a, to: undefined }, 0, 7)).should.eql({
        from: day('2026-01-30'),
        to: undefined,
      })
    })
  })

  test("the headless calendar renders react-day-picker's markup and classes, unstyled", async function () {
    const today = day('2026-01-15')
    await render(<template><Calendar @mode="single" @today={{today}} @name="plain" /></template>)
    const calendar = new CalendarView('plain')
    await calendar.classesOf().should.include('rdp-root')
    await calendar.attributeOf('element', 'data-slot').should.be.null()
    await calendar.read('caption').should.equal('January 2026')
    await calendar.classesOf(calendar.grids[0] ?? null).should.include('rdp-month_grid')
    await calendar.attributeOf(calendar.grids[0] ?? null, 'role').should.equal('grid')
    await calendar.classesOf('previousChevron').should.include('rdp-chevron')
    await calendar.read('weekdays').should.eql(['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'])
    // no outside days by default: their cells are hidden
    await calendar.read('isHidden', '2025-12-28').should.be.true()
    await calendar.read('buttonIn', '2025-12-28').should.be.null()
    await calendar.classesOf(calendar.cell('2026-01-15')).should.include('rdp-day')
    await calendar.classesOf(calendar.cell('2026-01-15')).should.include('rdp-today')
    await a11yAudit()
  })

  test('a modifier that moves focus off a day does not come to depend on the days', async function () {
    // See the same test of the styled Calendar. The listeners of the days read nothing of the
    // days. So a modifier that takes focus from a day does not run again at each render.
    class Field {
      @tracked version = 0
      @tracked value: CalendarValue = undefined
      runs = 0
      pick = (value: CalendarValue) => {
        this.value = value
        this.version += 1
      }
    }
    const field = new Field()
    const today = day('2026-01-15')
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
            @today={{today}}
            @value={{field.value}}
            @onValueChange={{field.pick}}
          />
        </div>
      </template>,
    )
    const calendar = new CalendarView()
    await calendar.select('2026-01-20')
    await calendar.read('selectedDays').should.eql(['2026-01-20'])
    // the pick runs the modifier, which takes focus
    await the(field.runs).should.equal(2)
    await calendar.focus('2026-01-20')
    await calendar.press('ArrowRight')
    await calendar.read('focusedDay').should.equal('2026-01-21')
    // a render of the calendar alone does not run it
    await the(field.runs).should.equal(2)
    await a11yAudit()
  })

  test('@classNames replaces the classes of the parts it names', async function () {
    const today = day('2026-01-15')
    await render(
      <template>
        <Calendar
          @mode="single"
          @today={{today}}
          @classNames={{hash day="cell" today="cell-today" day_button="day"}}
        />
      </template>,
    )
    const calendar = new CalendarView()
    await calendar.classesOf(calendar.cell('2026-01-15')).should.include('cell')
    await calendar.classesOf(calendar.cell('2026-01-15')).should.include('cell-today')
    await calendar.classesOf(calendar.cell('2026-01-15')).should.not.include('rdp-day')
    await calendar.classesOf(calendar.button('2026-01-15')).should.include('day')
    await a11yAudit()
  })

  test('a <:chevron> block draws the chevrons, told which way each points', async function () {
    const today = day('2026-01-15')
    await render(
      <template>
        <Calendar @mode="single" @today={{today}} @captionLayout="dropdown">
          <:chevron as |orientation className|>
            <span class={{className}} data-orientation={{orientation}}></span>
          </:chevron>
        </Calendar>
      </template>,
    )
    const calendar = new CalendarView()
    await calendar.read('previousChevronsPointing', 'left').should.not.have.length(0)
    await calendar.read('nextChevronsPointing', 'right').should.not.have.length(0)
    await calendar.read('dropdownChevrons').should.have.length(2)
    await a11yAudit()
  })
})
