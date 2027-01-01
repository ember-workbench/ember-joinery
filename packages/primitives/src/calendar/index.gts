import Component from '@glimmer/component'
import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { visuallyHidden } from '../visually-hidden.gts'
import {
  CalendarState,
  type CalendarArgs,
  type CalendarClassNames,
  type CalendarDay,
  type CalendarMonth,
} from './state.ts'

export {
  CalendarState,
  defaultCalendarClassNames,
  defaultCalendarFormatters,
  defaultCalendarLabels,
} from './state.ts'
export type {
  CalendarArgs,
  CalendarClassNames,
  CalendarDay,
  CalendarDropdownOption,
  CalendarFormatters,
  CalendarLabels,
  CalendarModifiers,
  CalendarMode,
  CalendarMonth,
  CalendarSelectDetails,
  CalendarValue,
  CalendarWeek,
  CalendarWeekday,
  CaptionLayout,
} from './state.ts'
export {
  addDays,
  addToRange,
  calendarLocale,
  calendarSystem,
  isMatch,
  isSameDay,
  isoDate,
  parseIsoDate,
  rangeIncludesDate,
  startOfDay,
  weekInfo,
} from './dates.ts'
export type {
  CalendarLocale,
  CalendarSystem,
  DateAfter,
  DateBefore,
  DateInterval,
  DateRange,
  DayOfWeek,
  DayOfWeekNumber,
  Matcher,
  WeekInfo,
} from './dates.ts'

/** Which way a chevron points: back, forward, or down (a dropdown's). */
export type ChevronOrientation = 'left' | 'right' | 'down'

export interface CalendarSignature {
  Args: CalendarArgs & {
    /**
     * A class for each part and state, as react-day-picker's `classNames`; each replaces that
     * part's `rdp-<part>`.
     */
    classNames?: Partial<CalendarClassNames>
    /** Its name, for `CalendarHarness` (`data-test-jn-name`). */
    name?: string
  }
  Blocks: {
    /** A chevron of your own, in place of the default: which way it points, and its class. */
    chevron: [orientation: ChevronOrientation, className: string]
    /** What a day's button shows, in place of its number (`day.label`). */
    day: [day: CalendarDay]
  }
  Element: HTMLDivElement
}

const isLeft = (orientation: ChevronOrientation) => orientation === 'left'
const isRight = (orientation: ChevronOrientation) => orientation === 'right'
const flag = (value: boolean | undefined) => (value ? 'true' : undefined)
const bool = (value: boolean) => (value ? 'true' : 'false')
const join = (...classes: (string | undefined)[]) => classes.filter(Boolean).join(' ')

/**
 * A calendar's chevron, react-day-picker's own: the default where no `<:chevron>` block is given.
 */
const Chevron: TOC<{ Args: { orientation: ChevronOrientation; class: string } }> = <template>
  <svg class={{@class}} width="24" height="24" viewBox="0 0 24 24" aria-hidden="true">
    {{#if (isLeft @orientation)}}
      <polygon points="16 18.112 9.81111111 12 16 5.87733333 14.0888889 4 6 12 14.0888889 20" />
    {{else if (isRight @orientation)}}
      <polygon points="8 18.112 14.18888889 12 8 5.87733333 9.91111111 4 18 12 9.91111111 20" />
    {{else}}
      <polygon points="6.77 8 12.5 13.57 18.24 8 20 9.72 12.5 17 5 9.72" />
    {{/if}}
  </svg>
</template>

/**
 * A calendar, headless: react-day-picker's `DayPicker`, which Joinery's `<Calendar>` replaces.
 * It renders react-day-picker's markup (a grid for each month, with its caption and weekday
 * names, and a button for each day) with react-day-picker's `rdp-*` classes, or yours
 * (`@classNames`), and no styles; the styled `<Calendar>` in `@ember-joinery/ember` renders the
 * same from the same `CalendarState`, in shadcn's style.
 *
 *   <Calendar @mode="single" @value={{this.date}} @onValueChange={{this.setDate}} />
 *   <Calendar @mode="range" @numberOfMonths={{2}} @disabled={{this.isPast}} />
 *
 * Dates go in and out as `Date`s, a range as `{ from, to }`, and every name and number comes
 * from Intl in `@locale`, so there is no date library. The days are a grid: one is in the tab
 * order, and the arrow keys, Page Up and Down, Home and End move between them.
 */
export class Calendar extends Component<CalendarSignature> {
  state = new CalendarState(
    () => this.args,
    () => this.args.classNames,
    this,
  )

  get cls(): CalendarClassNames {
    return this.state.classNames
  }

  get rootClass(): string {
    return this.cls.root
  }

  get requiredAttribute(): string | undefined {
    const required = this.args.required
    return required === undefined ? undefined : bool(required)
  }

  get navLabel(): string | undefined {
    return this.state.labels.labelNav(this.state.locale) || undefined
  }

  get previousLabel(): string {
    return this.state.labels.labelPrevious(this.state.previousMonth, this.state.locale)
  }

  get nextLabel(): string {
    return this.state.labels.labelNext(this.state.nextMonth, this.state.locale)
  }

  get monthDropdownLabel(): string {
    return this.state.labels.labelMonthDropdown(this.state.locale)
  }

  get yearDropdownLabel(): string {
    return this.state.labels.labelYearDropdown(this.state.locale)
  }

  get weekNumberHeaderLabel(): string {
    return this.state.labels.labelWeekNumberHeader(this.state.locale)
  }

  get weekNumberHeader(): string {
    return this.state.formatters.formatWeekNumberHeader(this.state.locale)
  }

  get multipleMonths(): string | undefined {
    return flag(this.state.numberOfMonths > 1)
  }

  get previousDisabled(): boolean {
    return !this.state.previousMonth
  }

  get nextDisabled(): boolean {
    return !this.state.nextMonth
  }

  dropdownClass = (part: 'months_dropdown' | 'years_dropdown'): string =>
    join(this.cls.dropdown, this.cls[part])

  <template>
    <div
      class={{this.rootClass}}
      dir={{@dir}}
      data-mode={{@mode}}
      data-required={{this.requiredAttribute}}
      data-multiple-months={{this.multipleMonths}}
      data-week-numbers={{flag @showWeekNumber}}
      data-test-jn="calendar"
      data-test-jn-name={{@name}}
      {{this.state.root}}
      ...attributes
    >
      <div class={{this.cls.months}}>
        {{#unless @hideNavigation}}
          <Nav @calendar={{this}} @isOwn={{has-block "chevron"}} as |to className|>{{yield
              to
              className
              to="chevron"
            }}</Nav>
        {{/unless}}
        {{#each this.state.months key="key" as |month|}}
          <div class={{this.cls.month}} data-test-jn-part="month" data-test-jn-value={{month.key}}>
            <div class={{this.cls.month_caption}}>
              <Caption
                @calendar={{this}}
                @month={{month}}
                @isOwn={{has-block "chevron"}}
                as |to className|
              >{{yield to className to="chevron"}}</Caption>
            </div>
            {{! eslint-disable-next-line ember/template-no-redundant-role, ember/template-table-groups -- A grid is not a table. Weekdays has the thead. }}
            <table
              role="grid"
              aria-multiselectable={{bool this.state.isMultiselectable}}
              aria-label={{month.gridLabel}}
              class={{this.cls.month_grid}}
              data-test-jn-part="grid"
            >
              {{#unless @hideWeekdays}}
                <Weekdays @calendar={{this}} />
              {{/unless}}
              <tbody class={{this.cls.weeks}}>
                {{#each month.weeks key="key" as |week|}}
                  <WeekRow @calendar={{this}} @week={{week}} @hasDay={{has-block "day"}} as |day|>
                    {{yield day to="day"}}
                  </WeekRow>
                {{/each}}
              </tbody>
            </table>
          </div>
        {{/each}}
      </div>
    </div>
  </template>
}

/** What a part takes that draws a chevron. Its block is the caller's `<:chevron>`. */
interface ChevronPartSignature {
  Args: {
    calendar: Calendar
    /** Whether the caller draws the chevrons. */
    isOwn: boolean
  }
  Blocks: { default: CalendarSignature['Blocks']['chevron'] }
}

/** The caller's chevron, or the default one. */
const ChevronMark: TOC<ChevronPartSignature & { Args: { orientation: ChevronOrientation } }> =
  <template>
    {{#if @isOwn}}
      {{yield @orientation @calendar.cls.chevron}}
    {{else}}
      <Chevron @orientation={{@orientation}} @class={{@calendar.cls.chevron}} />
    {{/if}}
  </template>

/** The buttons to the month before and the month after. */
const Nav: TOC<ChevronPartSignature> = <template>
  <nav class={{@calendar.cls.nav}} aria-label={{@calendar.navLabel}} data-test-jn-part="nav">
    <button
      type="button"
      class={{@calendar.cls.button_previous}}
      tabindex={{if @calendar.previousDisabled "-1"}}
      aria-disabled={{flag @calendar.previousDisabled}}
      aria-label={{@calendar.previousLabel}}
      data-test-jn-part="previous"
      {{on "click" @calendar.state.goToPrevious}}
    >
      <ChevronMark
        @calendar={{@calendar}}
        @orientation="left"
        @isOwn={{@isOwn}}
        as |to className|
      >{{yield to className}}</ChevronMark>
    </button>
    <button
      type="button"
      class={{@calendar.cls.button_next}}
      tabindex={{if @calendar.nextDisabled "-1"}}
      aria-disabled={{flag @calendar.nextDisabled}}
      aria-label={{@calendar.nextLabel}}
      data-test-jn-part="next"
      {{on "click" @calendar.state.goToNext}}
    >
      <ChevronMark
        @calendar={{@calendar}}
        @orientation="right"
        @isOwn={{@isOwn}}
        as |to className|
      >{{yield to className}}</ChevronMark>
    </button>
  </nav>
</template>

interface DropdownSignature extends ChevronPartSignature {
  Args: ChevronPartSignature['Args'] & {
    /** The choices, or none for the text alone. */
    options: CalendarMonth['monthOptions']
    text: string
    label: string
    part: string
    class: string
    onChange: (event: Event) => void
  }
}

/** The month or the year of a caption: a select over its text, or the text alone. */
const Dropdown: TOC<DropdownSignature> = <template>
  {{#if @options}}
    <span
      data-disabled={{flag @calendar.args.disableNavigation}}
      class={{@calendar.cls.dropdown_root}}
    >
      <select
        class={{@class}}
        aria-label={{@label}}
        disabled={{@calendar.args.disableNavigation}}
        data-test-jn-part={{@part}}
        {{on "change" @onChange}}
      >
        {{#each @options as |choice|}}
          <option
            value={{choice.value}}
            disabled={{choice.disabled}}
            selected={{choice.selected}}
          >{{choice.label}}</option>
        {{/each}}
      </select>
      <span class={{@calendar.cls.caption_label}} aria-hidden="true">
        {{@text}}
        <ChevronMark
          @calendar={{@calendar}}
          @orientation="down"
          @isOwn={{@isOwn}}
          as |to className|
        >{{yield to className}}</ChevronMark>
      </span>
    </span>
  {{else}}
    <span>{{@text}}</span>
  {{/if}}
</template>

/** A month's caption: its dropdowns, or its name. */
const Caption: TOC<ChevronPartSignature & { Args: { month: CalendarMonth } }> = <template>
  {{#if @calendar.state.hasDropdowns}}
    <div class={{@calendar.cls.dropdowns}}>
      <Dropdown
        @calendar={{@calendar}}
        @options={{@month.monthOptions}}
        @text={{@month.monthText}}
        @part="month-dropdown"
        @class={{@calendar.dropdownClass "months_dropdown"}}
        @label={{@calendar.monthDropdownLabel}}
        @onChange={{fn @calendar.state.changeMonth @month}}
        @isOwn={{@isOwn}}
        as |to className|
      >{{yield to className}}</Dropdown>
      <Dropdown
        @calendar={{@calendar}}
        @options={{@month.yearOptions}}
        @text={{@month.yearText}}
        @part="year-dropdown"
        @class={{@calendar.dropdownClass "years_dropdown"}}
        @label={{@calendar.yearDropdownLabel}}
        @onChange={{fn @calendar.state.changeYear @month}}
        @isOwn={{@isOwn}}
        as |to className|
      >{{yield to className}}</Dropdown>
      <span role="status" aria-live="polite" data-test-jn-part="caption" {{visuallyHidden}}>
        {{@month.caption}}
      </span>
    </div>
  {{else}}
    <span
      class={{@calendar.cls.caption_label}}
      role="status"
      aria-live="polite"
      data-test-jn-part="caption"
    >{{@month.caption}}</span>
  {{/if}}
</template>

/** The names of the days of the week. */
const Weekdays: TOC<{ Args: { calendar: Calendar } }> = <template>
  <thead aria-hidden="true">
    <tr class={{@calendar.cls.weekdays}}>
      {{#if @calendar.args.showWeekNumber}}
        <th
          aria-label={{@calendar.weekNumberHeaderLabel}}
          class={{@calendar.cls.week_number_header}}
          scope="col"
        >{{@calendar.weekNumberHeader}}</th>
      {{/if}}
      {{#each @calendar.state.weekdays key="key" as |weekday|}}
        <th
          aria-label={{weekday.label}}
          class={{@calendar.cls.weekday}}
          scope="col"
          data-test-jn-part="weekday"
        >{{weekday.name}}</th>
      {{/each}}
    </tr>
  </thead>
</template>

interface WeekRowSignature {
  Args: {
    calendar: Calendar
    week: CalendarMonth['weeks'][number]
    /** Whether the caller draws what a day shows. */
    hasDay: boolean
  }
  Blocks: { default: [day: CalendarDay] }
}

/** A week: its number, then its days. */
const WeekRow: TOC<WeekRowSignature> = <template>
  <tr class={{@calendar.cls.week}} data-test-jn-part="week">
    {{#if @calendar.args.showWeekNumber}}
      {{! eslint-disable-next-line ember/template-no-redundant-role -- The cell names its role, as in React DayPicker. }}
      <th
        aria-label={{@week.numberLabel}}
        class={{@calendar.cls.week_number}}
        scope="row"
        {{! eslint-disable-next-line ember/template-require-context-role -- The table is the grid. }}
        role="rowheader"
        data-test-jn-part="week-number"
      >{{@week.numberText}}</th>
    {{/if}}
    {{#each @week.days key="key" as |day|}}
      {{! eslint-disable-next-line ember/template-no-redundant-role -- The cell names its role, as in React DayPicker. }}
      <td
        class={{day.className}}
        {{! eslint-disable-next-line ember/template-require-context-role -- The <tr> is the row. }}
        role="gridcell"
        aria-selected={{flag day.modifiers.selected}}
        aria-label={{day.cellLabel}}
        data-day={{day.iso}}
        data-month={{day.outsideMonth}}
        data-selected={{flag day.modifiers.selected}}
        data-disabled={{flag day.modifiers.disabled}}
        data-hidden={{flag day.modifiers.hidden}}
        data-outside={{flag day.outside}}
        data-focused={{flag day.modifiers.focused}}
        data-today={{flag day.modifiers.today}}
        data-test-jn-part="day"
        data-test-jn-value={{day.iso}}
      >
        {{#if day.isButton}}
          {{! eslint-disable-next-line ember/template-no-nested-interactive -- The button of a day is in a gridcell, as in the ARIA grid pattern. }}
          <button
            type="button"
            class={{@calendar.cls.day_button}}
            disabled={{day.modifiers.disabled}}
            {{! eslint-disable-next-line ember/template-no-positive-tabindex -- It is 0 or -1. }}
            tabindex={{day.tabIndex}}
            aria-label={{day.buttonLabel}}
            data-day={{day.localeDate}}
            data-selected-single={{bool day.selectedSingle}}
            data-range-start={{bool day.modifiers.range_start}}
            data-range-end={{bool day.modifiers.range_end}}
            data-range-middle={{bool day.modifiers.range_middle}}
            data-test-jn-part="day-button"
            data-test-jn-value={{day.iso}}
            {{@calendar.state.dayEvents day}}
            {{@calendar.state.focusWhen day.modifiers.focused}}
          >
            {{#if @hasDay}}
              {{yield day}}
            {{else}}
              {{day.label}}
            {{/if}}
          </button>
        {{else if day.isShown}}
          {{day.label}}
        {{/if}}
      </td>
    {{/each}}
  </tr>
</template>

export default Calendar
