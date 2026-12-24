import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Field, FieldDescription, FieldLabel } from '@ember-joinery/ember'
import { isInTopLayer, pressEscape, pressOutside, the } from '@ember-joinery/test-support'
import {
  DatePicker,
  DateRangePicker,
  toIsoDate,
  type DateRange,
} from '@ember-joinery/power-calendar'
import { PickerHarness } from 'test-app/tests/helpers/harnesses/components/power-date-picker'

class State {
  @tracked date: Date | undefined = undefined
  @tracked range: DateRange | undefined = undefined
  @tracked open = false
  sent: unknown[] = []
  record = (value: unknown) => {
    this.sent.push(value)
  }
  keep = (date: Date | undefined) => {
    this.sent.push(date)
    this.date = date
  }
  keepRange = (range: DateRange | undefined) => {
    this.sent.push(range)
    this.range = range
  }
  setOpen = (open: boolean) => {
    this.sent.push(open)
    this.open = open
  }
}

const iso = (value: unknown) => (value instanceof Date ? toIsoDate(value) : value)
const isoRange = (range: unknown) => {
  if (!range) return range
  const { from, to } = range as DateRange
  return { from: iso(from), to: iso(to) }
}

const MARCH_4 = new Date(2026, 2, 4)

module('Integration | components | power-date-picker', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders an outlined Button showing the date, or the placeholder', async function () {
    await render(
      <template>
        <DatePicker @name="empty" class="custom" style="width: 212px" />
        <DatePicker @name="chosen" @defaultValue={{MARCH_4}} @locale="en-US" />
      </template>,
    )
    const empty = new PickerHarness('empty')
    await empty.tagNameOf('element').should.equal('button')
    await empty.attributeOf('element', 'type').should.equal('button')
    await empty.classesOf('element').should.include('jn-button')
    await empty.classesOf('element').should.include('jn-button-variant-outline')
    await empty.classesOf('element').should.include('jn-date-picker-trigger')
    // ...attributes adds a class
    await empty.classesOf('element').should.include('custom')
    await empty.attributeOf('element', 'data-slot').should.equal('date-picker')
    await empty.attributeOf('element', 'data-test-jn').should.equal('date-picker')
    await empty.attributeOf('element', 'data-test-jn-name').should.equal('empty')
    await empty.attributeOf('element', 'data-empty').should.equal('true')
    await empty.attributeOf('element', 'aria-haspopup').should.equal('dialog')
    await empty.attributeOf('element', 'aria-expanded').should.equal('false')
    await empty.read('text').should.equal('Pick a date')
    await empty.read('isEmpty').should.be.true()
    await empty.read('placeholder').should.equal('Pick a date')
    await empty.read('isRange').should.be.false()
    await empty.attributeOf('icon', 'data-icon').should.equal('inline-end')
    // a caller's class sizes it
    await the(empty.element.offsetWidth).should.equal(212)

    const chosen = new PickerHarness('chosen')
    await chosen.read('text').should.equal('March 4, 2026')
    await chosen.read('isEmpty').should.be.false()
    await chosen.attributeOf('element', 'data-empty').should.equal('false')
    // the placeholder is muted (data-[empty=true]:text-muted-foreground)
    await empty
      .styleOf('element', 'color')
      .should.not.equal(await chosen.styleOf('element', 'color'))
    await a11yAudit()
  })

  test('it opens the calendar in a Popover, focused on the chosen day, and a choice closes it', async function () {
    const state = new State()
    await render(
      <template>
        <DatePicker
          @name="due"
          @defaultValue={{MARCH_4}}
          @onValueChange={{state.record}}
          @locale="en-US"
        />
      </template>,
    )
    const due = new PickerHarness('due')
    await due.open()
    await due.read('isOpen').should.be.true()
    // the calendar is in the top layer
    await the(isInTopLayer(due.content!)).should.be.true()
    await due.classesOf('content').should.include('jn-popover-content')
    await due.classesOf('content').should.include('jn-date-picker-content')
    await due.attributeOf('content', 'role').should.equal('dialog')
    // upstream's p-0
    await due.styleOf('content', 'padding-top').should.equal('0px')
    await due.calendar.read('month').should.equal('March 2026')
    // focus is on the chosen day
    await due.calendar.read('focusedDay').should.equal('2026-03-04')
    await due.locate('calendarElement').should.not.be.absent()
    // in a popover, the calendar's background is transparent
    await due.styleOf('calendarElement', 'background-color').should.equal('rgba(0, 0, 0, 0)')

    await due.calendar.select('2026-03-18')
    // a choice closes it
    await due.read('isOpen').should.be.false()
    await due.read('text').should.equal('March 18, 2026')
    await the(state.sent.map(iso)).should.eql(['2026-03-18'])
    // focus goes back to the trigger
    await due.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })

  test('with no date, focus goes to today; Escape and a press outside close it unchanged', async function () {
    const state = new State()
    await render(
      <template>
        <button type="button">Elsewhere</button>
        <DatePicker @name="due" @onValueChange={{state.record}} />
      </template>,
    )
    const due = new PickerHarness('due')
    await due.open()
    await due.calendar.read('focusedDay').should.equal(toIsoDate(new Date()))
    await due.calendar.nextMonth()
    await pressEscape()
    await due.read('isOpen').should.be.false()
    await due.isFocusedAt('trigger').should.be.true()

    await due.open()
    // it opens on the month again, not the one paged to
    await due.calendar.read('shownMonth').should.equal(toIsoDate(new Date()).slice(0, 7))
    await pressOutside()
    await due.read('isOpen').should.be.false()
    // nothing was chosen
    await the(state.sent).should.eql([])
    await a11yAudit()
  })

  test('controlled: @value and @open', async function () {
    const state = new State()
    state.date = MARCH_4
    await render(
      <template>
        <DatePicker
          @name="due"
          @value={{state.date}}
          @onValueChange={{state.record}}
          @open={{state.open}}
          @onOpenChange={{state.setOpen}}
          @locale="en-US"
        />
      </template>,
    )
    const due = new PickerHarness('due')
    await due.open()
    await due.read('isOpen').should.be.true()
    await due.calendar.select('2026-03-09')
    await the(state.sent.map(iso)).should.eql([true, '2026-03-09', false])
    // it waits for @value
    await due.read('text').should.equal('March 4, 2026')
    state.date = new Date(2026, 2, 9)
    await rerender()
    await due.read('text').should.equal('March 9, 2026')
    await a11yAudit()
  })

  test('in a Field, the label names the button, then the value it shows', async function () {
    await render(
      <template>
        <Field>
          <FieldLabel for="check-in">Check-in</FieldLabel>
          <DatePicker
            @name="check-in"
            @id="check-in"
            @defaultValue={{MARCH_4}}
            @describedBy="check-in-hint"
            @locale="en-US"
          />
          <FieldDescription id="check-in-hint">The first night</FieldDescription>
        </Field>
      </template>,
    )
    const checkIn = new PickerHarness('check-in')
    await checkIn.attributeOf('trigger', 'id').should.equal('check-in')
    await checkIn.read('label').should.equal('Check-in March 4, 2026')
    await checkIn.attributeOf('trigger', 'aria-describedby').should.equal('check-in-hint')
    await checkIn.locate('labelElement').click()
    // a press on the label presses the button
    await checkIn.read('isOpen').should.be.true()
    await a11yAudit()
  })

  test('@format, @locale, @placeholder, @icon and @iconPosition', async function () {
    const full: Intl.DateTimeFormatOptions = { dateStyle: 'full' }
    await render(
      <template>
        <DatePicker
          @name="full"
          @defaultValue={{MARCH_4}}
          @format={{full}}
          @locale="en-US"
          @iconPosition="inline-start"
        />
        <DatePicker @name="fr" @defaultValue={{MARCH_4}} @locale="fr-FR" />
        <DatePicker @name="plain" @placeholder="Choisir une date" @icon={{null}} />
      </template>,
    )
    const fullDate = new PickerHarness('full')
    await fullDate.read('text').should.equal('Wednesday, March 4, 2026')
    await fullDate.attributeOf('icon', 'data-icon').should.equal('inline-start')
    await new PickerHarness('fr').read('text').should.equal('4 mars 2026')
    const plain = new PickerHarness('plain')
    await plain.read('text').should.equal('Choisir une date')
    await plain.locate('icon').should.be.absent()
    await new PickerHarness('fr').open()
    await new PickerHarness('fr').calendar.read('month').should.equal('mars 2026')
    await a11yAudit()
  })

  test('@disabled, @invalid and the calendar options', async function () {
    const weekend = ['Sat', 'Sun']
    await render(
      <template>
        <DatePicker @name="off" @disabled={{true}} />
        <DatePicker
          @name="limited"
          @invalid={{true}}
          @defaultValue={{MARCH_4}}
          @minDate="2026-03-02"
          @maxDate="2026-03-27"
          @disabledDates={{weekend}}
          @label="Ship date"
        />
      </template>,
    )
    const off = new PickerHarness('off')
    await off.read('isDisabled').should.be.true()
    await off.pressTrigger()
    await off.read('isOpen').should.be.false()

    const limited = new PickerHarness('limited')
    await limited.read('isInvalid').should.be.true()
    await limited.open()
    await limited.calendar.read('label').should.equal('Ship date')
    await limited.calendar.read('isDayDisabled', '2026-03-01').should.be.true()
    await limited.calendar.read('isDayDisabled', '2026-03-07').should.be.true()
    await limited.calendar.read('isDayDisabled', '2026-03-30').should.be.true()
    await limited.calendar.read('isDayDisabled', '2026-03-27').should.be.false()
    await limited.calendar.read('isPreviousDisabled').should.be.true()
    await limited.calendar.read('isNextDisabled').should.be.true()
    await a11yAudit()
  })

  module('with an input', function () {
    test('it renders an Input Group: the input, then a calendar button at its end', async function () {
      const date = new Date(2025, 5, 1)
      const format: Intl.DateTimeFormatOptions = { day: '2-digit', month: 'long', year: 'numeric' }
      await render(
        <template>
          <Field class="mx-auto w-48">
            <FieldLabel for="date-required">Subscription Date</FieldLabel>
            <DatePicker
              @name="subscription"
              @trigger="input"
              @id="date-required"
              @defaultValue={{date}}
              @format={{format}}
              @locale="en-US"
              @placeholder="June 01, 2025"
            />
          </Field>
        </template>,
      )
      const subscription = new PickerHarness('subscription')
      await subscription.classesOf('element').should.include('jn-input-group')
      await subscription.attributeOf('element', 'role').should.equal('group')
      await subscription.attributeOf('element', 'data-test-jn').should.equal('date-picker')
      await subscription.attributeOf('input', 'id').should.equal('date-required')
      await subscription.classesOf('input').should.include('jn-input-group-input')
      await subscription.read('text').should.equal('June 01, 2025')
      await subscription.read('label').should.equal('Subscription Date')
      await subscription.read('placeholder').should.equal('June 01, 2025')
      await subscription.read('triggerLabel').should.equal('Select date')
      await subscription.classesOf('trigger').should.include('jn-input-group-button')
      // the button is at the inline end
      await the((await subscription.boxOf('trigger')).left).should.be.above(
        (await subscription.boxOf('input')).left,
      )
      await a11yAudit()
    })

    test('typing a date chooses it; ArrowDown opens the calendar; a choice fills the input', async function () {
      const state = new State()
      await render(
        <template>
          <DatePicker
            @name="due"
            @trigger="input"
            @value={{state.date}}
            @onValueChange={{state.keep}}
            @locale="en-US"
          />
        </template>,
      )
      const due = new PickerHarness('due')
      await due.typeDate('June 1, 2025')
      await the(iso(state.date)).should.equal('2025-06-01')
      // left, the input shows the date as written
      await due.read('text').should.equal('June 1, 2025')

      await due.typeDate('next week')
      // text that names no day doesn't change it
      await the(iso(state.date)).should.equal('2025-06-01')
      // and stays as typed
      await due.read('text').should.equal('next week')

      // ArrowDown is taken
      await due.read('pressKeyInInput', 'ArrowDown').should.be.true()
      await due.read('isOpen').should.be.true()
      await due.calendar.read('month').should.equal('June 2025')
      await due.calendar.select('2025-06-12')
      await due.read('isOpen').should.be.false()
      await due.read('text').should.equal('June 12, 2025')
      // focus goes back to the input
      await due.isFocusedAt('input').should.be.true()

      await due.typeDate('')
      // emptied, it is cleared
      await the(state.date).should.be.undefined()
      await a11yAudit()
    })

    test('the calendar button opens it; Escape sends focus back to the input', async function () {
      await render(
        <template><DatePicker @name="due" @trigger="input" @defaultValue={{MARCH_4}} /></template>,
      )
      const due = new PickerHarness('due')
      await due.open()
      await due.read('isOpen').should.be.true()
      await due.calendar.read('focusedDay').should.equal('2026-03-04')
      await pressEscape()
      await due.read('isOpen').should.be.false()
      await due.isFocusedAt('input').should.be.true()
      await a11yAudit()
    })
  })

  test('right to left, it lays out and moves as the calendar does', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <DatePicker @name="due" @defaultValue={{MARCH_4}} @locale="ar" style="width: 212px" />
        </DirectionProvider>
      </template>,
    )
    const due = new PickerHarness('due')
    const button = await due.boxOf('trigger')
    const icon = await due.boxOf('icon')
    // the chevron is at the inline end, the left
    await the(icon.left).should.be.below(button.left + button.width / 2)
    await due.open()
    await due.calendar.focusDay('2026-03-04')
    await due.calendar.pressKey('ArrowLeft')
    await due.calendar.read('focusedDay').should.equal('2026-03-05')
    await settled()
    await a11yAudit()
  })

  module('DateRangePicker', function () {
    test('two presses choose the range; only then does it change and close', async function () {
      const state = new State()
      state.range = { from: new Date(2026, 0, 20), to: new Date(2026, 1, 9) }
      await render(
        <template>
          <DateRangePicker
            @name="stay"
            @value={{state.range}}
            @onValueChange={{state.keepRange}}
            @locale="en-US"
          />
        </template>,
      )
      const stay = new PickerHarness('stay')
      await stay.read('isRange').should.be.true()
      await stay.attributeOf('element', 'data-test-jn').should.equal('date-range-picker')
      await stay.read('text').should.equal('Jan 20 – Feb 9, 2026')
      await stay.attributeOf('icon', 'data-icon').should.equal('inline-start')

      await stay.open()
      await stay.calendar.read('kind').should.equal('range')
      await stay.calendar.read('month').should.equal('January 2026')
      await stay.calendar.select('2026-01-05')
      // one end: still open
      await stay.read('isOpen').should.be.true()
      // and nothing sent
      await the(state.sent).should.eql([])
      await stay.calendar.read('selected').should.eql(['2026-01-05'])
      await stay.calendar.select('2026-01-08')
      await stay.read('isOpen').should.be.false()
      await the(state.sent.map(isoRange)).should.eql([{ from: '2026-01-05', to: '2026-01-08' }])
      await stay.read('text').should.equal('Jan 5 – 8, 2026')
      await stay.isFocusedAt('trigger').should.be.true()
      await a11yAudit()
    })

    test('closing it halfway keeps the range there was', async function () {
      const range = { from: new Date(2026, 2, 4), to: new Date(2026, 2, 9) }
      await render(
        <template>
          <DateRangePicker @name="stay" @defaultValue={{range}} @locale="en-US" />
        </template>,
      )
      const stay = new PickerHarness('stay')
      await stay.open()
      await stay.calendar.select('2026-03-20')
      await stay.close()
      await stay.read('text').should.equal('Mar 4 – 9, 2026')
      await stay.open()
      // it opens on the range there is
      await stay.calendar.read('selected').should.have.length(6)
      await stay.close()

      await stay.selectRange('2026-03-12', '2026-03-10')
      // the ends are put in order
      await stay.read('text').should.equal('Mar 10 – 12, 2026')
      await a11yAudit()
    })

    test('controlled: a close @open refuses keeps the start chosen and the month paged to', async function () {
      const state = new State()
      state.open = true
      const range = { from: new Date(2026, 2, 4), to: new Date(2026, 2, 9) }
      const refuse = (open: boolean) => state.sent.push(open)
      await render(
        <template>
          <DateRangePicker
            @name="stay"
            @defaultValue={{range}}
            @open={{state.open}}
            @onOpenChange={{refuse}}
            @locale="en-US"
          />
        </template>,
      )
      const stay = new PickerHarness('stay')
      await stay.calendar.select('2026-03-20')
      await stay.calendar.nextMonth()
      await pressEscape()
      // it asked to close
      await the(state.sent).should.eql([false])
      // but @open kept it open
      await stay.read('isOpen').should.be.true()
      // on the month paged to
      await stay.calendar.read('shownMonth').should.equal('2026-04')
      await stay.calendar.previousMonth()
      // with the start chosen
      await stay.calendar.read('selected').should.eql(['2026-03-20'])

      state.open = false
      await settled()
      state.open = true
      await settled()
      // closed by @open, it forgets both
      await stay.calendar.read('shownMonth').should.equal('2026-03')
      await stay.calendar.read('selected').should.have.length(6)
      await a11yAudit()
    })

    test('with an input, both dates can be typed', async function () {
      const state = new State()
      await render(
        <template>
          <DateRangePicker
            @name="stay"
            @trigger="input"
            @value={{state.range}}
            @onValueChange={{state.keepRange}}
            @locale="en-US"
          />
        </template>,
      )
      const stay = new PickerHarness('stay')
      await stay.read('triggerLabel').should.equal('Select dates')
      await stay.read('placeholder').should.equal('Pick a date')
      await stay.typeDate('Mar 9, 2026 - Mar 4, 2026')
      await the(isoRange(state.range)).should.eql({ from: '2026-03-04', to: '2026-03-09' })
      // written back in full
      await stay.read('text').should.equal('Mar 4, 2026 – Mar 9, 2026')

      await stay.selectRange('2026-03-15', '2026-03-17')
      await stay.read('text').should.equal('Mar 15, 2026 – Mar 17, 2026')
      await stay.isFocusedAt('input').should.be.true()
      await stay.typeDate('')
      await the(state.range).should.be.undefined()
      await a11yAudit()
    })
  })
})
