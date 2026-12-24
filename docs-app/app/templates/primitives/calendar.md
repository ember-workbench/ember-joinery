# Calendar

A calendar to pick a day, several days or a range. It is Joinery's replacement for React
DayPicker, the base of upstream's Calendar. It takes DayPicker's options and renders DayPicker's
markup, with its `rdp-*` classes or yours. It has no styles. The styled
[Calendar](/components/calendar.md) renders the same markup from the same state, in shadcn's
style.

<Example @name="calendar-headless" @title="Up to five days off, on weekdays" />

## Usage

```gts
import { Calendar } from '@ember-joinery/primitives/calendar'

<template>
  <Calendar
    @mode="range"
    @numberOfMonths={{2}}
    @value={{this.range}}
    @onValueChange={{this.setRange}}
    @classNames={{this.classes}}
  />
</template>
```

- **No date library.** Days go in and out as `Date`s at local midnight, and a range as
  `{ from, to }`. Day arithmetic is native. Names, numbers and week starts come from `Intl` in
  `@locale` (the app's [translator](/internationalization/index.md)'s, else `en-US`, as in
  DayPicker). Thus `@locale="es"` starts the week on a Monday and names it `lunes`. `@calendar`
  takes any calendar that `Intl` knows (`persian`, `islamic-umalqura`, `hebrew`…). Its months
  come from `Intl`'s own reading of each day. `@numerals` sets the digits (`arabext`).
- **Selection.** `@mode` is `single`, `multiple` or `range`. `@value` with `@onValueChange`
  controls the selection, even when the value is unset, as DayPicker's `selected` with
  `onSelect` does. With `@defaultValue`, or with neither, the calendar keeps the selection.
  `@required`, `@min`, `@max` and `@excludeDisabled` are DayPicker's.
- **Months.** `@month`, `@defaultMonth` and `@onMonthChange` control the first month that shows.
  `@numberOfMonths` shows more. `@startMonth` and `@endMonth` set the limits.
  `@captionLayout="dropdown"` gives each month a month and a year `<select>`.
- **Days.** `@disabled`, `@hidden` and `@modifiers` take matchers (a date, dates,
  `{ from, to }`, `{ before }`, `{ after }`, `{ dayOfWeek }`, a function). The cell of a day
  gets a class for each modifier that it has (`rdp-today`, `rdp-selected`…, or
  `@modifiersClassNames`'). It also gets `data-*` attributes for its state.
- **Classes.** `@classNames` replaces DayPicker's class for any part or state. The parts are
  `root`, `months`, `month`, `nav`, `button_previous`, `button_next`, `chevron`,
  `month_caption`, `caption_label`, `dropdowns`, `dropdown_root`, `dropdown`, `months_dropdown`,
  `years_dropdown`, `month_grid`, `weekdays`, `weekday`, `weeks`, `week`, `week_number_header`,
  `week_number`, `day` and `day_button`. The states are `today`, `outside`, `disabled`,
  `hidden`, `focused`, `selected`, `range_start`, `range_middle` and `range_end`.
- **Blocks.** `<:chevron as |orientation className|>` draws the chevrons in place of
  DayPicker's: `left`, `right`, or `down` in a dropdown. `<:day as |day|>` draws the content of
  a day's button.

The state behind it is `CalendarState`. The styled Calendar renders from it too. For markup of
your own, build one with `new CalendarState(() => this.args, () => this.args.classNames, this)`.
The last argument, the component, is where its labels and locale find the app's translator. Put
`{{this.state.dayEvents day}}` on the button of each day. It handles the clicks, focus and keys
of that day. The
module also exports its date helpers: `addDays`, `startOfDay`, `isSameDay`, `isoDate` and
`parseIsoDate` (`yyyy-MM-dd` in local time). It also exports `isMatch(date, matchers)`,
`rangeIncludesDate`, `addToRange` (DayPicker's), `calendarSystem(id)` (a calendar's months and
years), `calendarLocale(locale, calendar,
numerals)` (its Intl formatting) and `weekInfo(locale)`.

## API

It takes every argument of the styled [Calendar](/components/calendar.md#api-reference) except
`@buttonVariant`, with DayPicker's defaults (`@showOutsideDays` is `false`). It also takes:

| Argument      | Type                          | What it does                                              |
| ------------- | ----------------------------- | --------------------------------------------------------- |
| `@classNames` | `Partial<CalendarClassNames>` | A class for each part and state, in place of `rdp-<part>` |

The keyboard, the grid's ARIA and `CalendarHarness` are the same as the styled Calendar's. See
its [Keyboard interactions](/components/calendar.md#keyboard-interactions) and
[Testing](/components/calendar.md#testing).
