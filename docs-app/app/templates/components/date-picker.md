# Date Picker

A date picker component with range and presets.

<Example @name="date-picker-demo" @title="Date Picker" />

## Installation

The Date Picker is a composition of the [Popover](/components/popover.md) and the
[Calendar](/components/calendar.md) components, so it comes with `@ember-joinery/ember`:

```bash
pnpm add @ember-joinery/ember
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add calendar popover button
```

It also copies the components that they use: Icon.

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the components where you use them:

```gts
import { Button, Calendar, Popover } from '@ember-joinery/ember'
```

## Usage

```gts
import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { Calendar as CalendarIcon } from 'lucide'
import { Button, Calendar, Icon, Popover } from '@ember-joinery/ember'

const LONG = new Intl.DateTimeFormat('en-US', { dateStyle: 'long' })
const ORDINAL = new Intl.PluralRules('en-US', { type: 'ordinal' })
const SUFFIXES: Partial<Record<Intl.LDMLPluralRule, string>> = { one: 'st', two: 'nd', few: 'rd' }

/** date-fns' `format(date, "PPP")`, `November 10th, 2026`, from Intl. */
function format(date: Date): string {
  const suffix = SUFFIXES[ORDINAL.select(date.getDate())] ?? 'th'
  return LONG.formatToParts(date)
    .map(part => (part.type === 'day' ? `${part.value}${suffix}` : part.value))
    .join('')
}

export default class ExampleDatePicker extends Component {
  @tracked date: Date | undefined

  setDate = (date: Date | undefined) => (this.date = date)

  <template>
    <Popover as |p|>
      <Button
        @variant="outline"
        data-empty={{if this.date "false" "true"}}
        class="w-[280px] justify-start text-left font-normal data-[empty=true]:text-muted-foreground"
        {{p.trigger}}
      >
        <Icon @icon={{CalendarIcon}} />
        {{#if this.date}}{{format this.date}}{{else}}<span>Pick a date</span>{{/if}}
      </Button>
      <p.Content class="w-auto p-0">
        <Calendar @mode="single" @value={{this.date}} @onValueChange={{this.setDate}} />
      </p.Content>
    </Popover>
  </template>
}
```

See the [Calendar](/components/calendar.md) page for everything the calendar takes, and the
[Popover](/components/popover.md) page for the popover.

Upstream writes the date with date-fns' `format(date, "PPP")`. Joinery has no date library. Its
dates are `Date`s, and `Intl` writes them (`toLocaleDateString`, `Intl.DateTimeFormat`). In a few
lines, the snippet above and the examples below write `PPP` from `Intl`. This includes the ordinal
suffix (`November 10th, 2026`).

## Composition

You build a date picker from `Popover` and `Calendar` (there is no `DatePicker` root component):

```text
Popover
├── {{p.trigger}} on your Button (or p.Trigger)
└── p.Content
    └── Calendar
```

## Basic

A basic date picker component.

<Example @name="date-picker-basic" @title="Basic" />

## Range Picker

A date picker component to select a range of dates.

<Example @name="date-picker-range" @title="Range Picker" />

## Date of Birth

A date picker component to select a date of birth. This component includes a dropdown caption layout
for date and month selection.

<Example @name="date-picker-dob" @title="Date of Birth" />

It controls the popover (`@open` and `@onOpenChange`), so that a pick can close it. When the popover
closes, focus goes back to the button.

## Input

A date picker component with an input field to select a date.

<Example @name="date-picker-input" @title="Input" />

The input and the calendar share the date. What you type moves the calendar (`@month` and
`@onMonthChange`). A pick writes the input. `ArrowDown` in the input opens the calendar.

## Time Picker

A date picker component with a time input field to select a time.

<Example @name="date-picker-time" @title="Time Picker" />

## Natural Language Picker

This component uses the `chrono-node` library to parse natural language dates.

<Example @name="date-picker-natural-language" @title="Natural Language Picker" />

`chrono-node` is the example's own dependency (`pnpm add chrono-node`), as it is upstream's.
Joinery's components need no date library.

## RTL

Joinery's components get their direction from the nearest `dir` (see
[Direction](/primitives/direction.md)). Right to left, the popover opens at the trigger's right edge
(`@align="start"`). The calendar's week runs from the right. The left arrow moves to the next day.

<Example @name="date-picker-rtl" @title="RTL" @dir="rtl" />

Upstream passes react-day-picker's `arSA` locale to the calendar, and date-fns' locale to `format`.
Joinery's calendar takes the locale as a tag, `@locale="ar-SA"`. The example writes date-fns' `arSA`
`PPP` (`نوفمبر 10, 2026`) from `Intl`'s parts in the same locale.

## API Reference

A date picker has no API of its own. See [Popover](/components/popover.md#api-reference) and
[Calendar](/components/calendar.md#api-reference). The examples use these arguments:

| Where       | Argument                                          | What it does here                                     |
| ----------- | ------------------------------------------------- | ----------------------------------------------------- |
| `Popover`   | `@open`, `@onOpenChange`                          | Control it, so a pick can close it                    |
| `p.Content` | `@align`, `@alignOffset`, `@sideOffset`           | Place it at the trigger's start or end                |
| `Calendar`  | `@mode`                                           | `single` (a `Date`) or `range` (`{ from, to }`)       |
| `Calendar`  | `@value`, `@onValueChange`                        | The date picked, and each new one                     |
| `Calendar`  | `@defaultMonth`, or `@month` and `@onMonthChange` | The month it opens on: the date's, or one you control |
| `Calendar`  | `@captionLayout="dropdown"`                       | Month and year dropdowns, to go back years            |
| `Calendar`  | `@numberOfMonths`                                 | Two months for a range                                |
| `Calendar`  | `@locale`, `@dir`                                 | Its language, names and direction                     |

`data-empty` on the trigger is the examples' own, as in upstream. It is `"true"` while there is no
date, and `data-[empty=true]:text-muted-foreground` makes the text grey.

## Keyboard interactions

The [APG date picker dialog](https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/examples/datepicker-dialog/)'s
keys, from the Popover and the Calendar:

| Key                            | What it does                                                        |
| ------------------------------ | ------------------------------------------------------------------- |
| `Space`, `Enter`               | On the trigger, opens or closes it; on a day, picks it              |
| `Tab`, `Shift` + `Tab`         | Moves between the month buttons and the day in the tab order, round |
| `ArrowLeft`, `ArrowRight`      | The previous or next day (flipped right to left)                    |
| `ArrowUp`, `ArrowDown`         | The same day of the previous or next week                           |
| `PageUp`, `PageDown`           | The same day of the previous or next month                          |
| `Shift` + `PageUp`, `PageDown` | The same day of the previous or next year                           |
| `Home`, `End`                  | The first or last day of the week                                   |
| `Esc`                          | Closes it, and moves focus back to the trigger                      |
| `ArrowDown` in the input       | Opens it (the input examples' own, as upstream's)                   |

When it opens, focus moves to its first button, the previous month's, as in Radix. `Tab` moves on to
the next month's button, then to the selected day (or today). When it closes, with `Esc` or a pick
that closes it, focus goes back to the trigger.

## Accessibility

- The content is a `dialog` that its trigger names (`aria-labelledby`), so the content has the
  trigger's name. Where a field's label names the button, the content has that label as its name.
  This is `Date` in the Basic and Time examples, `Date Picker Range` and `Date of birth`. In the
  input examples, the name is the button's `aria-label` (`Select date`). In the demo and the
  right-to-left example, the name is the date (or `Pick a date`) that the button shows. To name the
  content yourself, give it `aria-label`.
- Each day of the calendar is a button with its whole date as its name. The days are in a `grid`
  with its month as its name. See [Calendar](/components/calendar.md#accessibility).
- In the Basic, Range, Date of Birth and Time examples, the field's label names the button (`for`
  and `id`). Upstream does the same. A screen reader reads the label as the button's name (`Date`,
  in the Basic example). It reads the date that the button shows as its text. In the input examples,
  the calendar button's `aria-label` names it.
- In the input examples, the popover is in the input group's addon, as in upstream. A press in the
  addon that is not on a button focuses the input. This includes a press inside the open calendar
  but not on one of its buttons. Upstream does the same, because React's events bubble out of its
  portal.

## Testing

`DatePickerHarness` from `@ember-joinery/test-support` drives a date picker. It is a
[`PopoverHarness`](/components/popover.md#testing) (give the `Popover` a `@name`), with the calendar
in its content. To pick a day, it opens the popover and goes to the day's month. It uses the
dropdowns if the calendar has them, else the previous and next buttons. Then it presses the day. A
day is a `Date` or `yyyy-MM-dd`:

```ts
import { DatePickerHarness } from '@ember-joinery/test-support'

const picker = new DatePickerHarness('due') // <Popover @name="due">
await picker.read('text').should.equal('Pick a date')
await picker.pick('2026-03-04')
await picker.read('text').should.equal('March 4th, 2026')
await picker.calendar.read('selectedDays').should.eql(['2026-03-04'])
await new DatePickerHarness('stay').pickRange('2026-03-04', '2026-03-09')
```

| Member                                   | What it is                                                                          |
| ---------------------------------------- | ----------------------------------------------------------------------------------- |
| `calendar`                               | The `CalendarHarness` of the calendar in the content (there only while it is open)  |
| `text`                                   | What the trigger shows: the date as written, or the placeholder                     |
| `shows(day)`                             | Whether the open calendar shows the day in its own month                            |
| `showMonth(day)`                         | Opens it and goes to the day's month; throws when the calendar cannot go there      |
| `pick(day)`                              | Opens it, goes to the day's month and presses the day                               |
| `pickRange(from, to)`                    | Picks only that range, whatever the calendar holds; throws when it will not take it |
| `open()`, `close()`, `isOpen`, `trigger` | The popover's, and the rest of `PopoverHarness`                                     |

On a press, a calendar in range mode moves only one end of a whole range, as react-day-picker's
does. So `pickRange()` presses `from` until the range starts and ends there (or has no end yet).
Then it presses `to`. While the calendar is open, it checks that the range ends there.

The trigger's `data-empty` is the examples' own (see the API Reference), so test it as an
attribute: `await picker.attributeOf('trigger', 'data-empty').should.equal('true')`. For an input beside
the picker, read and fill the input with `InputGroupHarness`.

This harness is not the [Power Calendar](/components/power-date-picker.md) add-on's
`DatePickerHarness` (from `@ember-joinery/power-calendar/test-support`). That harness drives the
add-on's own `DatePicker` component. To use both in one test, import one of them under another name.

## Upstream

shadcn/ui's [Date Picker](https://ui.shadcn.com/docs/components/radix/date-picker), from
`apps/v4/content/docs/components/radix/date-picker.mdx` and its examples at
shadcn-ui/ui@8ab2771, in the Nova style.
