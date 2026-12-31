# Power Calendar

A calendar to choose a day, in shadcn's Calendar look, on ember-power-calendar.

<div class="callout">

**An opt-in add-on.** Power Calendar is its own package, `@ember-joinery/power-calendar`, built
on [ember-power-calendar](https://ember-power-calendar.com) 2. Nothing in Joinery's core packages
imports it. An app that does not install it does not load ember-power-calendar. For a calendar
with no dependency at all, Joinery's own [Calendar](/components/calendar.md), in
`@ember-joinery/ember`, ports shadcn's.

</div>

`PowerCalendar` is ember-power-calendar's calendar (its days, its selection, its month paging),
drawn as shadcn's [Calendar](https://ui.shadcn.com/docs/components/radix/calendar). The month's
caption is between ghost Buttons for the previous and next month. Below it is a grid of the
month's days, each a ghost icon Button. Today is shaded and the chosen day filled.

It follows the style, base colour and radius that you pick. Each style's Calendar rule sets its
padding, `--cell-size` and `--cell-radius`.
[Power Calendar Range](/components/power-calendar-range.md) chooses a range of days, and
[Power Calendar Multiple](/components/power-calendar-multiple.md) chooses several days. The
[Power Date Picker](/components/power-date-picker.md) opens a calendar in a Popover.

<Example @name="power-calendar-demo" @title="Power Calendar" />

## Installation

Power Calendar is an add-on, so it comes in its own package. Its dependency is
ember-power-calendar. Its peer, ember-concurrency, goes beside it:

```bash
pnpm add @ember-joinery/power-calendar @ember-joinery/ember ember-concurrency
```

`npx ember-joinery add` cannot copy the source of an add-on package yet
([Copy components](/getting-started/copy.md)). Install the package.

It ships no CSS of its own, and it does not need ember-power-calendar's style sheet. Joinery's
`joinery.css` (or any of its styles) styles its parts, as it does every component. Import that
once (see [Installation](/getting-started/installation.md)). Then import the components where you
use them:

```gts
import { PowerCalendar } from '@ember-joinery/power-calendar'
```

ember-power-calendar calculates its dates through a "date library" that an app registers (its
moment and luxon packages are two). This add-on registers one, built on the browser's `Date` and
`Intl`, when the first calendar starts. It does not do this if the app registered one already. So
there is nothing to set up, and no date package to install. The add-on also exports its date
library, as `nativeDateLibrary` (and `ensureDateLibrary()`), for an app that registers it itself.

## Usage

```gts
<PowerCalendar @value={{this.date}} @onValueChange={{this.setDate}} class="rounded-lg border" />
```

The value is a `Date` at local midnight. A press on a day chooses it. A second press on the
chosen day clears it (`undefined`), as upstream's does, unless the calendar is `@required`.

The value works controlled or uncontrolled, as in Joinery's other components. To control it, pass
`@value` (even while it is `undefined`). Keep what `@onValueChange` sends. Or pass
`@defaultValue`, and the calendar does the rest.

The month shown is the chosen day's, else today's. `@defaultCenter` starts it elsewhere.
`@center` (any day in the month) controls it. `@onCenterChange` receives each change that the
nav buttons or the keyboard make.

## Days that cannot be chosen

`@minDate` and `@maxDate` (a `Date` or `YYYY-MM-DD`) limit the days. The calendar cannot show the
months outside them: their nav button is `aria-disabled`. `@disabledDates` takes the days to
disable: `Date`s, `YYYY-MM-DD` strings, or weekdays (`'Sat'`, `'Sun'`), as ember-power-calendar
reads them. Formwright's weekday picker, as a calendar of its own:

<Example @name="power-calendar-disabled-days" @title="Weekdays in November and December" />

## Locale, week and weekdays

`@locale` (a BCP 47 locale) names the month, the weekdays and each day. The week starts on the
locale's first day, unless `@startOfWeek` (0 for Sunday to 6) sets another. `@weekdayFormat`
sets the format of the weekdays over the columns: `short` (`Mon`, the default), `min` (`M`) or
`long`. Each header's accessible name is the weekday in full. `@showDaysAround={{false}}` leaves
the first and last weeks' days of the months around blank.

## RTL

Joinery's components get their direction from the nearest `dir`, which a
`DirectionProvider` sets. Right to left, the week runs from the right. The previous month's
button is on the right, with its chevron mirrored. The arrow keys flip.

<Example @name="power-calendar-rtl" @title="RTL" @dir="rtl" />

## API Reference

### PowerCalendar

| Argument                                 | Type                         | Default                        | What it does                                                         |
| ---------------------------------------- | ---------------------------- | ------------------------------ | -------------------------------------------------------------------- |
| `@value`                                 | `Date \| null`               |                                | The day chosen. Pass it (even `undefined`) to control it             |
| `@defaultValue`                          | `Date \| null`               |                                | The day chosen first, uncontrolled                                   |
| `@onValueChange`                         | `(date: Date \| undefined)`  |                                | Called with each day chosen, or `undefined` when it is cleared       |
| `@required`                              | `boolean`                    | `false`                        | Pressing the chosen day keeps it                                     |
| `@center`, `@defaultCenter`              | `Date`                       | the value's, or today          | The month shown, controlled or first                                 |
| `@onCenterChange`                        | `(center: Date)`             |                                | Called with a day of the month shown, whenever it changes            |
| `@minDate`, `@maxDate`                   | `Date \| string`             |                                | The first and last days that can be chosen (`YYYY-MM-DD` too)        |
| `@disabledDates`                         | `Array<Date \| string>`      |                                | Days that cannot be chosen: dates, `YYYY-MM-DD`, weekdays (`'Sat'`)  |
| `@locale`                                | `string`                     | the translator's               | The month's, the weekdays' and the days' language                    |
| `@startOfWeek`                           | `number`                     | the locale's                   | The week's first day, 0 (Sunday) to 6                                |
| `@weekdayFormat`                         | `'min' \| 'short' \| 'long'` | `short`                        | How the weekdays are written over the columns                        |
| `@showDaysAround`                        | `boolean`                    | `true`                         | Show the days of the months around, to fill the first and last weeks |
| `@disabled`                              | `boolean`                    | `false`                        | No day can be chosen (the months still page)                         |
| `@label`                                 | `string`                     | `Choose date`                  | The calendar's accessible name                                       |
| `@previousMonthLabel`, `@nextMonthLabel` | `string`                     | `Previous month`, `Next month` | The nav buttons' names                                               |
| `@name`                                  | `string`                     |                                | Its name, for `PowerCalendarHarness`                                 |

Its attributes (a `class`, a size such as `[--cell-size:--spacing(10)]`) go on
ember-power-calendar's root, a `group`.

### Data attributes

| Element              | Attributes                                                                                                                                           |
| -------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------- |
| The root             | `data-slot="calendar"`, `data-disabled`, `data-test-jn="power-calendar"`, `data-test-jn-name`                                                        |
| The grid             | `data-slot="calendar-grid"`, `data-test-jn-part="grid"`                                                                                              |
| A day's cell         | `data-day`, `data-selected`, `data-today`, `data-outside`, `data-disabled`, `data-hidden`, `data-range-start`, `data-range-middle`, `data-range-end` |
| A day                | `data-date` (`YYYY-MM-DD`), `data-selected-single`, `data-range-*` (`true`/`false`), `data-test-jn-part="day"`, `data-test-jn-value`                 |
| The caption, the nav | `data-test-jn-part="caption"`, `"previous"`, `"next"`; each weekday header `"weekday"`                                                               |

## Keyboard interactions

| Key                       | What it does                                                                                |
| ------------------------- | ------------------------------------------------------------------------------------------- |
| `Tab`                     | Into the grid, on the chosen day, else today, else the month's first day that can be chosen |
| `ArrowLeft`, `ArrowRight` | The day before or after (flipped right to left)                                             |
| `ArrowUp`, `ArrowDown`    | The same day a week before or after                                                         |
| `Home`, `End`             | The week's first or last day                                                                |
| `PageUp`, `PageDown`      | The same day a month before or after; with `Shift`, a year                                  |
| `Enter`, `Space`          | Chooses the day                                                                             |

Each key skips the days that the user cannot choose. When the day that it lands on is in
another month, the calendar shows that month. This keyboard pattern is WAI-ARIA's date picker
grid. ember-power-calendar's own days move by the arrow keys alone, the same way in both
directions.

## Accessibility

- The calendar is a `group` named by `@label`. Its days are a `grid` named by the month's
  caption. The caption announces itself (`aria-live`) when the month changes. Each weekday header
  is a `columnheader` named by the weekday in full.
- Each day is a button that is the grid's cell (`role="gridcell"`). Its full date names it
  ("Wednesday, March 4, 2026"). It has `aria-selected`, and today has `aria-current="date"`. A
  day that the user cannot choose is `disabled`.
- Today keeps its text color and highlight when it appears in the grid of an adjacent month.
- The grid has one tab stop, so Tab passes through it in one step. ember-power-calendar's own
  days leave every day out of the tab order until one has focus. Joinery's days do not.
- react-day-picker's nav is a `<nav>`. This nav is a plain group of two buttons. So a page with
  several calendars does not repeat a landmark that navigates nowhere.

## Testing

`PowerCalendarHarness`, from `@ember-joinery/power-calendar/test-support`, drives all three
calendars. Days are `YYYY-MM-DD` strings. The harness pages to a day's month with the nav
buttons, and presses the day, as a user does. It reads the state from the grid's ARIA. Each
example's **Test** tab uses it.

```ts
import { PowerCalendarHarness } from '@ember-joinery/power-calendar/test-support'

const calendar = new PowerCalendarHarness('due') // <PowerCalendar @name="due">
await calendar.select('2026-03-04')
await calendar.read('selected').should.eql(['2026-03-04'])
await calendar.read('month').should.equal('March 2026')
await calendar.focusDay('2026-03-04')
await calendar.pressKey('ArrowRight')
await calendar.read('focusedDay').should.equal('2026-03-05')
```

| Member                                                                 | What it is                                                              |
| ---------------------------------------------------------------------- | ----------------------------------------------------------------------- |
| `kind`                                                                 | `single`, `range` or `multiple`                                         |
| `label`, `month`, `shownMonth`                                         | Its name, the caption ("March 2026") and the month shown (`2026-03`)    |
| `weekdays`, `weekdayNames`                                             | The weekday headers as they read, and in full                           |
| `days`, `selected`, `today`, `tabStop`, `focusedDay`                   | The month's days, the chosen ones, today, the tab stop, the focused day |
| `day(date)`, `anyDay(date)`, `dayLabel(date)`                          | A day's button in the month shown (or around it), and its name          |
| `isDayDisabled(date)`, `isDaySelected(date)`                           | A day's state, in the month shown                                       |
| `previousButton`, `nextButton`, `isPreviousDisabled`, `isNextDisabled` | The nav buttons, and whether they do nothing                            |
| `previousMonth()`, `nextMonth()`, `goTo(date)`                         | Pages a month, or to a day's month                                      |
| `select(date)`, `selectRange(from, to)`, `selectDays(...dates)`        | Presses days                                                            |
| `focusDay(date)`, `pressKey(key, modifiers)`                           | Focuses a day; presses a key on the focused element                     |

## Built on

[ember-power-calendar](https://ember-power-calendar.com) 2: its `PowerCalendar` component holds
the selection and the month, and pages the month (an ember-concurrency task). Its Days component
builds the days and tracks focus. Joinery subclasses it to draw shadcn's markup and to move as
WAI-ARIA's grid does. Formwright's `@ember-formwright/power-calendar` offers its date pickers as
form controls. This package is the standalone components, for use without a form library.
