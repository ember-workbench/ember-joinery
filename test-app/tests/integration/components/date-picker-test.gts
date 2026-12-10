import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { isoDate, parseIsoDate, type DateRange } from '@ember-joinery/primitives/calendar'
import { Button, Calendar, Field, FieldLabel, InputGroup, Popover } from '@ember-joinery/ember'
import {
  DatePickerHarness,
  InputGroupHarness,
  PopoverHarness,
  pressKey,
  tab,
  the,
} from '@ember-joinery/test-support'

const day = parseIsoDate
// Thursday 15 January 2026; the month's grid runs from Sunday 28 December to Saturday 31 January.
const TODAY = day('2026-01-15')

const LONG = new Intl.DateTimeFormat('en-US', { dateStyle: 'long' })
const SHORT = new Intl.DateTimeFormat('en-US', { month: 'short', day: '2-digit', year: 'numeric' })

/** `January 20, 2026`. */
const long = (date: Date) => LONG.format(date)
/** `Jan 20, 2026`, as date-fns' `LLL dd, y`. */
const short = (date: Date) => SHORT.format(date)

/** A picker's state: its date, its range, and whether it is open, as an example keeps them. */
class State {
  @tracked date: Date | undefined
  @tracked range: DateRange | undefined
  @tracked open = false
  @tracked text = ''

  setDate = (date: Date | undefined) => (this.date = date)
  setRange = (range: DateRange | undefined) => (this.range = range)
  setOpen = (open: boolean) => (this.open = open)
  setText = (text: string) => (this.text = text)
  /** As the date of birth example does: keep the day and close the popover. */
  pickAndClose = (date: Date | undefined) => {
    this.date = date
    this.open = false
  }
  /** As the input example does: keep the day, write it in the input, and close. */
  pickIntoInput = (date: Date | undefined) => {
    this.date = date
    this.text = date ? long(date) : ''
    this.open = false
  }
  openOnArrowDown = (event: KeyboardEvent) => {
    if (event.key === 'ArrowDown') {
      event.preventDefault()
      this.open = true
    }
  }
}

function focused(): Element | null {
  return document.activeElement
}

module('Integration | components | date picker', function (hooks) {
  setupRenderingTest(hooks)

  test('a Popover whose content holds a Calendar: the trigger shows the date, or a placeholder', async function () {
    const state = new State()
    await render(
      <template>
        <Popover @name="due" as |p|>
          <Button
            @variant="outline"
            data-empty={{if state.date "false" "true"}}
            class="w-[212px] justify-between"
            {{p.trigger}}
          >
            {{#if state.date}}{{long state.date}}{{else}}<span>Pick a date</span>{{/if}}
          </Button>
          <p.Content class="w-auto p-0" @align="start">
            <Calendar
              @mode="single"
              @value={{state.date}}
              @onValueChange={{state.setDate}}
              @defaultMonth={{state.date}}
              @today={{TODAY}}
            />
          </p.Content>
        </Popover>
      </template>,
    )
    const picker = new DatePickerHarness('due')
    await picker.read('text').should.equal('Pick a date')
    await picker.attributeOf('trigger', 'data-empty').should.equal('true')
    await picker.read('isOpen').should.be.false()
    // the calendar renders only while it is open
    await the(picker.calendar.exists).should.be.false()
    await a11yAudit()

    await picker.open()
    // the content is in the top layer
    await picker.read('isShown').should.be.true()
    await the(picker.calendar.exists).should.be.true()
    // today's month, with no date
    await the(picker.calendar.caption).should.equal('January 2026')
    // the trigger names the dialog
    await picker.read('label').should.equal('Pick a date')
    await picker.read('align').should.equal('start')
    await picker.attributeOf('content', 'role').should.equal('dialog')

    await picker.pick('2026-01-20')
    await picker.read('text').should.equal('January 20, 2026')
    await picker.attributeOf('trigger', 'data-empty').should.equal('false')
    await the(state.date && isoDate(state.date)).should.equal('2026-01-20')
    // an uncontrolled popover stays open, as upstream’s demo does
    await picker.read('isOpen').should.be.true()
    await the(picker.calendar.selectedDays).should.eql(['2026-01-20'])
    await a11yAudit()

    await picker.pressEscape()
    await picker.read('isOpen').should.be.false()
    // focus is back on the trigger
    await picker.isFocusedAt('trigger').should.be.true()
    await picker.open()
    await the(picker.calendar.caption).should.equal('January 2026')
    // it opens on the date picked
    await the(picker.calendar.isSelected('2026-01-20')).should.be.true()
    await a11yAudit()
  })

  test('closing on a pick: a controlled popover closes and gives focus back to the trigger', async function () {
    const state = new State()
    state.date = day('1990-07-14')
    await render(
      <template>
        <Field class="w-44">
          <FieldLabel for="dob">Date of birth</FieldLabel>
          <Popover @open={{state.open}} @onOpenChange={{state.setOpen}} @name="dob" as |p|>
            <Button @variant="outline" id="dob" class="justify-start" {{p.trigger}}>
              {{if state.date (long state.date) "Select date"}}
            </Button>
            <p.Content class="w-auto overflow-hidden p-0" @align="start">
              <Calendar
                @mode="single"
                @value={{state.date}}
                @defaultMonth={{state.date}}
                @captionLayout="dropdown"
                @onValueChange={{state.pickAndClose}}
                @today={{TODAY}}
              />
            </p.Content>
          </Popover>
        </Field>
      </template>,
    )
    const picker = new DatePickerHarness('dob')
    await picker.read('text').should.equal('July 14, 1990')

    await picker.open()
    // the trigger asks to open
    await the(state.open).should.be.true()
    // it opens on the month of the date
    await the(picker.calendar.months).should.eql(['1990-07-01'])
    await the(picker.calendar.monthDropdown()?.value).should.equal('6')
    await the(picker.calendar.yearDropdown()?.value).should.equal('1990')
    await a11yAudit()

    await picker.pick('1985-03-02')
    // a pick closes it
    await picker.read('isOpen').should.be.false()
    await the(state.open).should.be.false()
    await picker.read('text').should.equal('March 2, 1985')
    // focus goes back to the trigger
    await picker.isFocusedAt('trigger').should.be.true()

    state.open = true
    await settled()
    // it opens when @open says so
    await picker.read('isOpen').should.be.true()
    await the(picker.calendar.isSelected('1985-03-02')).should.be.true()
    await picker.pressOutside()
    // a press outside asks to close
    await the(state.open).should.be.false()
    await picker.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test("keyboard: the APG date picker dialog's keys", async function () {
    const state = new State()
    state.date = day('2026-01-20')
    await render(
      <template>
        <Popover @open={{state.open}} @onOpenChange={{state.setOpen}} @name="kb" as |p|>
          <Button @variant="outline" {{p.trigger}}>
            {{if state.date (long state.date) "Select date"}}
          </Button>
          <p.Content class="w-auto p-0" @align="start">
            <Calendar
              @mode="single"
              @value={{state.date}}
              @defaultMonth={{state.date}}
              @onValueChange={{state.pickAndClose}}
              @today={{TODAY}}
            />
          </p.Content>
        </Popover>
      </template>,
    )
    const picker = new DatePickerHarness('kb')
    // Enter or Space on the trigger, a button, is a click.
    await picker.locate('trigger').click()
    await picker.read('isOpen').should.be.true()
    const calendar = picker.calendar
    // focus moves to the first thing in it, as Radix’s
    await calendar.isFocusedAt('previousButton').should.be.true()

    await tab()
    await calendar.isFocusedAt('nextButton').should.be.true()
    await tab()
    // Tab reaches the selected day
    await the(calendar.focusedDay).should.equal('2026-01-20')
    await pressKey('ArrowRight')
    await the(calendar.focusedDay).should.equal('2026-01-21')
    await pressKey('ArrowDown')
    await the(calendar.focusedDay).should.equal('2026-01-28')
    await pressKey('PageDown')
    // the next month, shown
    await the(calendar.focusedDay).should.equal('2026-02-28')
    await the(calendar.caption).should.equal('February 2026')
    await pressKey('Home')
    // the start of the week
    await the(calendar.focusedDay).should.equal('2026-02-22')
    await tab()
    // Tab goes round inside the popover
    await calendar.isFocusedAt('previousButton').should.be.true()
    await tab({ shift: true })
    await the(calendar.focusedDay).should.equal('2026-02-22')

    // Enter on the focused day: its button is pressed
    await calendar.locate(focused()).click()
    // the pick closes it
    await picker.read('isOpen').should.be.false()
    await picker.read('text').should.equal('February 22, 2026')
    // focus goes back to the trigger
    await picker.isFocusedAt('trigger').should.be.true()

    await picker.locate('trigger').click()
    await tab()
    await tab()
    // the selected day is the tab stop
    await the(calendar.focusedDay).should.equal('2026-02-22')
    await pressKey('ArrowLeft')
    await picker.pressEscape()
    // Escape closes it
    await picker.read('isOpen').should.be.false()
    // and focus goes back to the trigger
    await picker.isFocusedAt('trigger').should.be.true()
    // moving focus picks nothing
    await picker.read('text').should.equal('February 22, 2026')
    await a11yAudit()
  })

  test('a range over two months: pickRange(), and the trigger shows both ends', async function () {
    const state = new State()
    state.range = { from: day('2026-01-20'), to: day('2026-02-09') }
    await render(
      <template>
        <Popover @name="stay" as |p|>
          <Button @variant="outline" class="justify-start px-2.5" {{p.trigger}}>
            {{#if state.range.from}}
              {{#if state.range.to}}
                {{short state.range.from}}
                -
                {{short state.range.to}}
              {{else}}
                {{short state.range.from}}
              {{/if}}
            {{else}}
              <span>Pick a date</span>
            {{/if}}
          </Button>
          <p.Content class="w-auto p-0" @align="start">
            <Calendar
              @mode="range"
              @defaultMonth={{state.range.from}}
              @value={{state.range}}
              @onValueChange={{state.setRange}}
              @numberOfMonths={{2}}
              @today={{TODAY}}
            />
          </p.Content>
        </Popover>
      </template>,
    )
    const picker = new DatePickerHarness('stay')
    await picker.read('text').should.equal('Jan 20, 2026 - Feb 09, 2026')

    await picker.open()
    await the(picker.calendar.captions).should.eql(['January 2026', 'February 2026'])
    await the(picker.calendar.rangePosition('2026-01-20')).should.equal('start')
    await the(picker.calendar.rangePosition('2026-02-09')).should.equal('end')
    // the second month counts as shown
    await the(picker.shows('2026-02-09')).should.be.true()
    // an outside day does not
    await the(picker.shows('2026-03-01')).should.be.false()

    await picker.pickRange('2026-03-02', '2026-04-10')
    // not Jan 20 - Apr 10
    await picker.read('text').should.equal('Mar 02, 2026 - Apr 10, 2026')
    await the(picker.calendar.captions).should.eql(['March 2026', 'April 2026'])
    await the(picker.calendar.rangePosition('2026-03-02')).should.equal('start')
    await the(picker.calendar.rangePosition('2026-04-10')).should.equal('end')
    // the range example stays open
    await picker.read('isOpen').should.be.true()
    await a11yAudit()
  })

  test('pickRange() picks just that range, whatever range the calendar holds', async function () {
    const state = new State()
    state.range = { from: day('2026-01-20'), to: day('2026-02-09') }
    await render(
      <template>
        <Popover @name="stay" as |p|>
          <Button @variant="outline" {{p.trigger}}>Stay</Button>
          <p.Content class="w-auto p-0" @align="start">
            <Calendar
              @mode="range"
              @defaultMonth={{state.range.from}}
              @value={{state.range}}
              @onValueChange={{state.setRange}}
              @numberOfMonths={{2}}
              @today={{TODAY}}
            />
          </p.Content>
        </Popover>
      </template>,
    )
    const picker = new DatePickerHarness('stay')
    const range = () => [state.range?.from, state.range?.to].map(date => date && isoDate(date))

    await picker.pickRange('2026-01-05', '2026-01-10')
    // starting before the range
    await the(range()).should.eql(['2026-01-05', '2026-01-10'])
    await picker.pickRange('2026-01-07', '2026-01-08')
    // inside it
    await the(range()).should.eql(['2026-01-07', '2026-01-08'])
    await picker.pickRange('2026-01-08', '2026-02-12')
    // from its end
    await the(range()).should.eql(['2026-01-08', '2026-02-12'])
    await picker.pickRange('2026-01-08', '2026-01-20')
    // from its start, inside it
    await the(range()).should.eql(['2026-01-08', '2026-01-20'])
    await picker.pickRange('2026-01-22', '2026-01-22')
    // one day
    await the(range()).should.eql(['2026-01-22', '2026-01-22'])
    await picker.pickRange('2026-01-22', '2026-01-24')
    // from a one-day range
    await the(range()).should.eql(['2026-01-22', '2026-01-24'])
    state.range = { from: day('2026-01-26'), to: undefined }
    await settled()
    await picker.pickRange('2026-01-12', '2026-01-14')
    // from a range with no end yet
    await the(range()).should.eql(['2026-01-12', '2026-01-14'])
    await the(picker.calendar.captions).should.eql(['January 2026', 'February 2026'])
    try {
      await picker.pickRange('2026-01-14', '2026-01-12')
      // it should have thrown
      await the(false).should.be.true()
    } catch (error) {
      await the(String(error)).should.include('takes from (2026-01-14) before to (2026-01-12)')
    }
    await a11yAudit()
  })

  test("pickRange() throws when the calendar won't take the range", async function () {
    const state = new State()
    await render(
      <template>
        <Popover @name="nights" as |p|>
          <Button @variant="outline" {{p.trigger}}>Nights</Button>
          <p.Content class="w-auto p-0" @align="start">
            <Calendar
              @mode="range"
              @value={{state.range}}
              @onValueChange={{state.setRange}}
              @max={{5}}
              @today={{TODAY}}
            />
          </p.Content>
        </Popover>
      </template>,
    )
    const picker = new DatePickerHarness('nights')
    await picker.pickRange('2026-01-05', '2026-01-09')
    await the([state.range?.from, state.range?.to].map(date => date && isoDate(date))).should.eql([
      '2026-01-05',
      '2026-01-09',
    ])
    try {
      await picker.pickRange('2026-01-12', '2026-01-25')
      // it should have thrown
      await the(false).should.be.true()
    } catch (error) {
      await the(String(error)).should.include("calendar didn't end the range on 2026-01-25")
    }
    await a11yAudit()
  })

  test('showMonth() and pick() go to the month: by the buttons, by the dropdowns, and no further than the calendar goes', async function () {
    const state = new State()
    await render(
      <template>
        <Popover @name="buttons" as |p|>
          <Button @variant="outline" {{p.trigger}}>Buttons</Button>
          <p.Content class="w-auto p-0">
            <Calendar
              @mode="single"
              @value={{state.date}}
              @onValueChange={{state.setDate}}
              @today={{TODAY}}
              @startMonth={{day "2025-11-01"}}
              @endMonth={{day "2026-04-30"}}
            />
          </p.Content>
        </Popover>
        <Popover @name="dropdowns" as |p|>
          <Button @variant="outline" {{p.trigger}}>Dropdowns</Button>
          <p.Content class="w-auto p-0">
            <Calendar
              @mode="single"
              @value={{state.date}}
              @onValueChange={{state.setDate}}
              @today={{TODAY}}
              @captionLayout="dropdown"
            />
          </p.Content>
        </Popover>
      </template>,
    )
    const buttons = new DatePickerHarness('buttons')
    await buttons.pick('2026-04-03')
    // three presses of next
    await the(buttons.calendar.caption).should.equal('April 2026')
    await the(state.date && isoDate(state.date)).should.equal('2026-04-03')
    await buttons.showMonth(day('2025-11-30'))
    // and back, for a Date
    await the(buttons.calendar.caption).should.equal('November 2025')
    try {
      await buttons.showMonth('2025-10-31')
      // it should have thrown
      await the(false).should.be.true()
    } catch (error) {
      await the(String(error)).should.include("calendar can't go to the month of 2025-10-31")
    }
    await buttons.close()

    const dropdowns = new DatePickerHarness('dropdowns')
    await dropdowns.pick('1936-02-29')
    // ninety years back, at once
    await the(dropdowns.calendar.months).should.eql(['1936-02-01'])
    await the(state.date && isoDate(state.date)).should.equal('1936-02-29')
    await the(dropdowns.calendar.isSelected('1936-02-29')).should.be.true()
    await a11yAudit()
  })

  test('right to left: the popover opens at its start, and the arrow keys flip', async function () {
    const state = new State()
    state.date = day('2026-01-20')
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Popover @name="rtl" as |p|>
            <Button @variant="outline" {{p.trigger}}>اختر تاريخًا</Button>
            <p.Content class="w-auto p-0" @align="start">
              <Calendar
                @mode="single"
                @value={{state.date}}
                @onValueChange={{state.setDate}}
                @defaultMonth={{state.date}}
                @today={{TODAY}}
                @locale="ar-SA"
              />
            </p.Content>
          </Popover>
        </DirectionProvider>
      </template>,
    )
    const picker = new DatePickerHarness('rtl')
    await picker.open()
    const content = picker.content!
    for (const animation of content.getAnimations()) animation.finish()
    await picker.read('align').should.equal('start')
    const edge = Math.abs(
      content.getBoundingClientRect().right - picker.trigger.getBoundingClientRect().right,
    )
    // its start, the right edge, meets the trigger's
    await the(edge <= 1).should.be.true()
    await the(getComputedStyle(content).direction).should.equal('rtl')
    // Arabic names, Latin digits
    await the(picker.calendar.caption).should.equal('يناير 2026')
    await picker.calendar.focus('2026-01-20')
    await pressKey('ArrowLeft')
    // left is the next day
    await the(picker.calendar.focusedDay).should.equal('2026-01-21')
    await pressKey('ArrowRight')
    await pressKey('ArrowRight')
    await the(picker.calendar.focusedDay).should.equal('2026-01-19')
    await picker.pick('2026-02-03')
    await the(state.date && isoDate(state.date)).should.equal('2026-02-03')
    await a11yAudit()
  })

  test('beside an input: ArrowDown in the input opens it, and a pick writes the input', async function () {
    const state = new State()
    state.text = 'January 20, 2026'
    state.date = day('2026-01-20')
    await render(
      <template>
        <InputGroup @name="subscription" as |g|>
          <g.Input
            aria-label="Subscription date"
            @value={{state.text}}
            @onValueChange={{state.setText}}
            {{on "keydown" state.openOnArrowDown}}
          />
          <g.Addon @align="inline-end">
            <Popover @open={{state.open}} @onOpenChange={{state.setOpen}} @name="input" as |p|>
              <g.Button @size="icon-xs" aria-label="Select date" {{p.trigger}} />
              <p.Content class="w-auto overflow-hidden p-0" @align="end">
                <Calendar
                  @mode="single"
                  @value={{state.date}}
                  @defaultMonth={{state.date}}
                  @onValueChange={{state.pickIntoInput}}
                  @today={{TODAY}}
                />
              </p.Content>
            </Popover>
          </g.Addon>
        </InputGroup>
      </template>,
    )
    const input = new InputGroupHarness('subscription')
    const picker = new DatePickerHarness('input')
    await the(picker.trigger.getAttribute('aria-label')).should.equal('Select date')
    // the addon that holds the trigger
    const addon = input.addons.find(element => element.contains(picker.trigger))!
    // the addon's has-[>button] margin reaches the button through the Popover's root
    await the(getComputedStyle(addon).marginInlineEnd).should.equal('-4.8px')

    await input.focus()
    await pressKey('ArrowDown')
    // ArrowDown opens it
    await picker.read('isOpen').should.be.true()
    await the(picker.calendar.isSelected('2026-01-20')).should.be.true()

    await picker.pick('2026-01-27')
    await picker.read('isOpen').should.be.false()
    await input.read('value').should.equal('January 27, 2026')
    await picker.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })

  test('DatePickerHarness is a PopoverHarness: it drives any popover, and says what it found', async function () {
    await render(
      <template>
        <Popover @name="plain" as |p|>
          <p.Trigger>Open</p.Trigger>
          <p.Content aria-label="Plain">Nothing to pick</p.Content>
        </Popover>
      </template>,
    )
    const picker = new DatePickerHarness('plain')
    await the(picker instanceof PopoverHarness).should.be.true()
    await picker.read('text').should.equal('Open')
    await picker.open()
    await the(picker.calendar.exists).should.be.false()
    try {
      await picker.pick('2026-01-20')
      // it should have thrown
      await the(false).should.be.true()
    } catch (error) {
      await the(String(error)).should.include('no calendar in popover "plain" found')
    }
    await a11yAudit()
  })
})
