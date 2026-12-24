# Power Calendar Range

A calendar to choose a range of days, in shadcn's Calendar look, on ember-power-calendar.

<div class="callout">

**An opt-in add-on.** Power Calendar Range is in `@ember-joinery/power-calendar`, built on
[ember-power-calendar](https://ember-power-calendar.com) 2, which nothing in Joinery's core
packages imports. Its installation is [Power Calendar's](/components/power-calendar.md).

</div>

`PowerCalendarRange` is ember-power-calendar's range calendar, drawn as shadcn's Calendar with
`mode="range"`. The first press chooses one end, and the second press chooses the other, in
either order. The ends are filled, and the days between them shaded, as one band.

<Example @name="power-calendar-range-demo" @title="Power Calendar Range" />

## Usage

```gts
import { PowerCalendarRange, type DateRange } from '@ember-joinery/power-calendar'

<PowerCalendarRange @value={{this.stay}} @onValueChange={{this.setStay}} />
```

The value is `{ from, to }`, `Date`s at local midnight, as shadcn's `DateRange` (react-day-picker's)
is. `@onValueChange` receives a value after each press: `{ from }` after the first (the end still
`undefined`), `{ from, to }` after the second. A third press starts a new range. If
`@proximitySelection` is on, it moves the nearer end instead. Like
[Power Calendar](/components/power-calendar.md), it works controlled or uncontrolled. It takes all
of Power Calendar's arguments.

## The shortest and longest range

`@minRange` and `@maxRange` are the fewest and most days between the two ends. Once the user
chooses a start, the end cannot be closer to it than `@minRange` or further than `@maxRange`. The
days outside these limits stay disabled until the range is whole. `@minRange` is 0 by default, so
a range can be one day. ember-power-calendar's own default is 1.

<Example @name="power-calendar-range-limits" @title="One to seven nights, from today on" />

## API Reference

### PowerCalendarRange

Every [Power Calendar](/components/power-calendar.md#api-reference) argument but `@required`,
and:

| Argument              | Type                 | Default             | What it does                                                        |
| --------------------- | -------------------- | ------------------- | ------------------------------------------------------------------- |
| `@value`              | `DateRange \| null`  |                     | The range, `{ from, to }`. Pass it (even `undefined`) to control it |
| `@defaultValue`       | `DateRange \| null`  |                     | The range first chosen, uncontrolled                                |
| `@onValueChange`      | `(range: DateRange)` |                     | Called after each press: `{ from }`, then `{ from, to }`            |
| `@minRange`           | `number`             | `0`                 | The fewest days between the ends                                    |
| `@maxRange`           | `number`             |                     | The most days between the ends                                      |
| `@proximitySelection` | `boolean`            | `false`             | With both ends chosen, a press moves the nearer one                 |
| `@label`              | `string`             | `Choose date range` | The calendar's accessible name                                      |

Its root is `data-test-jn="power-calendar-range"`, and its grid is `aria-multiselectable`. Each
day of the range is `aria-selected`. For the band, a day's cell and button have
`data-range-start`, `data-range-middle` and `data-range-end`, like react-day-picker's modifiers.

## Keyboard interactions

As [Power Calendar's](/components/power-calendar.md#keyboard-interactions): the arrow keys, Home,
End, Page Up and Page Down move through the days. They skip the days that cannot be the end.
Enter or Space presses a day.

## Testing

`PowerCalendarHarness` drives it, with `selectRange(from, to)` for both ends. `kind` is `range`.
`selected` lists every day of the range in the month shown.

```ts
const stay = new PowerCalendarHarness('stay')
await stay.selectRange('2026-11-12', '2026-11-16')
await stay.read('selected').should.have.length(5)
await stay.read('isDayDisabled', '2026-11-11').should.be.true()
```

## Built on

ember-power-calendar's `PowerCalendarRange`: its range building (in order, by proximity), its
`minRange` and `maxRange`, and its range days. Joinery draws the range days as shadcn's.
