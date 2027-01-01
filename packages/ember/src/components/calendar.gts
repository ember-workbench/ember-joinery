import Component from '@glimmer/component'
import { cached } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import { ChevronDown, ChevronLeft, ChevronRight } from 'lucide'
import {
  CalendarState,
  type CalendarArgs,
  type CalendarDay,
  type CalendarFormatters,
  type CalendarMonth,
} from '@ember-joinery/primitives/calendar'
import { visuallyHidden } from '@ember-joinery/primitives/visually-hidden'
import Icon from './icon.gts'
import { buttonClasses, type ButtonVariant } from './button.gts'

export interface CalendarSignature {
  Args: CalendarArgs & {
    /** The look of the previous and next buttons, as a Button's `@variant`. Default `ghost`. */
    buttonVariant?: ButtonVariant
    /** Its name, for `CalendarHarness` (`data-test-jn-name`). */
    name?: string
  }
  Blocks: {
    /**
     * What a day's button shows, in place of its number (`{{day.label}}`): upstream's custom
     * `DayButton`. The day has its `date`, `label`, `outside` and `modifiers`.
     */
    day: [day: CalendarDay]
  }
  Element: HTMLDivElement
}

/** shadcn's month dropdown: the short month name (`Jan`), where react-day-picker's is long. */
const formatMonthDropdown: CalendarFormatters['formatMonthDropdown'] = (month, locale) =>
  locale.format(month, { month: 'short' })

const flag = (value: boolean | undefined) => (value ? 'true' : undefined)
const bool = (value: boolean) => (value ? 'true' : 'false')

/**
 * A calendar to pick a date, several dates or a range: shadcn's Calendar, with Joinery's own
 * date picking in place of react-day-picker (no date library: dates go in and out as `Date`s,
 * and every name and number comes from Intl).
 *
 *   <Calendar @mode="single" @value={{this.date}} @onValueChange={{this.setDate}} class="rounded-lg border" />
 *   <Calendar @mode="range" @numberOfMonths={{2}} @captionLayout="dropdown" />
 *
 * It takes react-day-picker's options as arguments, with upstream's defaults: outside days
 * shown, the caption as a label, and ghost buttons. Its attributes go on the root.
 */
export default class Calendar extends Component<CalendarSignature> {
  /** The arguments the state reads, with upstream's defaults filled in. */
  @cached
  get options(): CalendarArgs {
    const args = { ...this.args }
    return {
      ...args,
      showOutsideDays: args.showOutsideDays ?? true,
      captionLayout: args.captionLayout ?? 'label',
      formatters: { formatMonthDropdown, ...args.formatters },
    }
  }

  state = new CalendarState(() => this.options, undefined, this)

  get navButtonClass(): string {
    return buttonClasses({ variant: this.args.buttonVariant ?? 'ghost' })
  }

  get requiredAttribute(): string | undefined {
    const required = this.args.required
    return required === undefined ? undefined : bool(required)
  }

  get multipleMonths(): string | undefined {
    return flag(this.state.numberOfMonths > 1)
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

  get previousDisabled(): boolean {
    return !this.state.previousMonth
  }

  get nextDisabled(): boolean {
    return !this.state.nextMonth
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

  <template>
    <div
      class="jn-calendar group/calendar rdp-root"
      data-slot="calendar"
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
      <div class="rdp-months">
        {{#unless @hideNavigation}}
          <Nav @calendar={{this}} />
        {{/unless}}
        {{#each this.state.months key="key" as |month|}}
          <div class="rdp-month" data-test-jn-part="month" data-test-jn-value={{month.key}}>
            <div class="rdp-month_caption">
              <Caption @calendar={{this}} @month={{month}} />
            </div>
            {{! eslint-disable-next-line ember/template-no-redundant-role, ember/template-table-groups -- A grid is not a table. Weekdays has the thead. }}
            <table
              role="grid"
              aria-multiselectable={{bool this.state.isMultiselectable}}
              aria-label={{month.gridLabel}}
              class="rdp-month_grid"
              data-test-jn-part="grid"
            >
              {{#unless @hideWeekdays}}
                <Weekdays @calendar={{this}} />
              {{/unless}}
              <tbody class="rdp-weeks">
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

interface PartSignature {
  Args: { calendar: Calendar }
}

/** The buttons to the month before and the month after. */
const Nav: TOC<PartSignature> = <template>
  <nav class="rdp-nav" aria-label={{@calendar.navLabel}} data-test-jn-part="nav">
    <button
      type="button"
      class="{{@calendar.navButtonClass}} rdp-button_previous"
      tabindex={{if @calendar.previousDisabled "-1"}}
      aria-disabled={{flag @calendar.previousDisabled}}
      aria-label={{@calendar.previousLabel}}
      data-test-jn-part="previous"
      {{on "click" @calendar.state.goToPrevious}}
    >
      <Icon @icon={{ChevronLeft}} class="jn-rtl-flip jn-size-4 rdp-chevron" />
    </button>
    <button
      type="button"
      class="{{@calendar.navButtonClass}} rdp-button_next"
      tabindex={{if @calendar.nextDisabled "-1"}}
      aria-disabled={{flag @calendar.nextDisabled}}
      aria-label={{@calendar.nextLabel}}
      data-test-jn-part="next"
      {{on "click" @calendar.state.goToNext}}
    >
      <Icon @icon={{ChevronRight}} class="jn-rtl-flip jn-size-4 rdp-chevron" />
    </button>
  </nav>
</template>

interface DropdownSignature {
  Args: {
    /** The choices, or none for the text alone. */
    options: CalendarMonth['monthOptions']
    text: string
    label: string
    part: string
    class: string
    disabled: boolean | undefined
    onChange: (event: Event) => void
  }
}

/** The month or the year of a caption: a select over its text, or the text alone. */
const Dropdown: TOC<DropdownSignature> = <template>
  {{#if @options}}
    <span data-disabled={{flag @disabled}} class="rdp-dropdown_root">
      <select
        class="rdp-dropdown {{@class}}"
        aria-label={{@label}}
        disabled={{@disabled}}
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
      <span class="rdp-caption_label" aria-hidden="true">{{@text}}<Icon
          @icon={{ChevronDown}}
          @size={{18}}
          class="jn-size-4 rdp-chevron"
        /></span>
    </span>
  {{else}}
    <span>{{@text}}</span>
  {{/if}}
</template>

/** A month's caption: its dropdowns, or its name. */
const Caption: TOC<{ Args: { calendar: Calendar; month: CalendarMonth } }> = <template>
  {{#if @calendar.state.hasDropdowns}}
    <div class="rdp-dropdowns">
      <Dropdown
        @options={{@month.monthOptions}}
        @text={{@month.monthText}}
        @part="month-dropdown"
        @label={{@calendar.monthDropdownLabel}}
        @disabled={{@calendar.args.disableNavigation}}
        @onChange={{fn @calendar.state.changeMonth @month}}
        @class="rdp-months_dropdown"
      />
      <Dropdown
        @options={{@month.yearOptions}}
        @text={{@month.yearText}}
        @part="year-dropdown"
        @label={{@calendar.yearDropdownLabel}}
        @disabled={{@calendar.args.disableNavigation}}
        @onChange={{fn @calendar.state.changeYear @month}}
        @class="rdp-years_dropdown"
      />
      <span
        role="status"
        aria-live="polite"
        data-test-jn-part="caption"
        {{visuallyHidden}}
      >{{@month.caption}}</span>
    </div>
  {{else}}
    <span
      class="rdp-caption_label"
      role="status"
      aria-live="polite"
      data-test-jn-part="caption"
    >{{@month.caption}}</span>
  {{/if}}
</template>

/** The names of the days of the week. */
const Weekdays: TOC<PartSignature> = <template>
  <thead aria-hidden="true">
    <tr class="rdp-weekdays">
      {{#if @calendar.args.showWeekNumber}}
        <th
          aria-label={{@calendar.weekNumberHeaderLabel}}
          class="rdp-week_number_header"
          scope="col"
        >{{@calendar.weekNumberHeader}}</th>
      {{/if}}
      {{#each @calendar.state.weekdays key="key" as |weekday|}}
        <th
          aria-label={{weekday.label}}
          class="rdp-weekday"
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
  <tr class="rdp-week" data-test-jn-part="week">
    {{#if @calendar.args.showWeekNumber}}
      {{! Upstream's WeekNumber is a td with react-day-picker's scope="row",
          which HTML allows only on a th (axe's scope-attr-valid); Joinery's
          leaves the scope off, and keeps its role. }}
      <td
        aria-label={{@week.numberLabel}}
        class="rdp-week_number"
        {{! eslint-disable-next-line ember/template-require-context-role -- The table is the grid. }}
        role="rowheader"
        data-test-jn-part="week-number"
      ><div class="jn-calendar-week-number">{{@week.numberText}}</div></td>
    {{/if}}
    {{#each @week.days key="key" as |day|}}
      {{! eslint-disable-next-line ember/template-no-redundant-role -- The cell names its role, as in React DayPicker. }}
      <td
        class="group/day {{day.className}}"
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
            class="jn-button group/button jn-button-variant-ghost jn-button-size-icon jn-calendar-day-button rdp-day rdp-day_button"
            data-slot="button"
            data-variant="ghost"
            data-size="icon"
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
