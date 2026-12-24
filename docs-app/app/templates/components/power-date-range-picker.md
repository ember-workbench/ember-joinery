# Power Date Range Picker

A date range picker: a Power Calendar Range in a Popover, opened from a button or an input.

<div class="callout">

**An opt-in add-on.** Power Date Range Picker is in `@ember-joinery/power-calendar`, built on
[ember-power-calendar](https://ember-power-calendar.com) 2, which nothing in Joinery's core
packages imports. Its installation is [Power Calendar's](/components/power-calendar.md).

</div>

`DateRangePicker` is shadcn's Range Picker (upstream's date-picker-range), made one component. It
is a Joinery [Popover](/components/popover.md) that holds a
[Power Calendar Range](/components/power-calendar-range.md). An outlined Button with a calendar
icon opens it. Or an input that the user can type both dates into opens it.

<Example @name="power-date-range-picker-demo" @title="Power Date Range Picker" />

## Usage

```gts
import { DateRangePicker, type DateRange } from '@ember-joinery/power-calendar'

<DateRangePicker @value={{this.stay}} @onValueChange={{this.setStay}} />
```

The first day pressed starts the range, and the second ends it, in either order. The value
changes, and the calendar closes, only after the second day. If the calendar closes in between
(Escape, a press outside), the old range stays, as in Formwright's date-range control. The button
writes the range with
`Intl`'s range format (`Jan 20 – Feb 9, 2026`; `@format` takes its options,
`{ dateStyle: 'medium' }` by default).

The value is `{ from, to }`. It works controlled or uncontrolled. It takes every
[Power Date Picker](/components/power-date-picker.md#api-reference) argument, and
[Power Calendar Range's](/components/power-calendar-range.md#api-reference) `@minRange` and
`@maxRange`. Its button's icon is a calendar at the inline start. With an input, its calendar
button's name is `Select dates`.

## Input

With `@trigger="input"`, the user types both dates, with a dash (or "to") between them:
`Mar 4, 2026 – Mar
9, 2026`. Text that names two days, each with its year, becomes the range (in order). When the
input loses focus, it writes both dates back in full.

<Example @name="power-date-range-picker-input" @title="Input" />

## Testing

`DatePickerHarness` drives it, as it does a DatePicker. `selectRange(from, to)` opens the
calendar and presses both ends. `isRange` is `true`.

```ts
const stay = new DatePickerHarness('stay')
await stay.selectRange('2026-03-04', '2026-03-09')
await stay.read('text').should.equal('Mar 4 – 9, 2026')
```

See [Power Date Picker](/components/power-date-picker.md#testing) for its members, and its
keyboard interactions and accessibility, which are this picker's too.
