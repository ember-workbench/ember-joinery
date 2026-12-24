# Controls

Joinery's inputs as Formwright controls (all but FileDrop; see [Not here](#not-here)).
`setupJoineryForms()` (or `registerJoineryControls()`) registers them, so a field names one
with `@control`:

| `@control`                                                                                                      | Joinery component                                 | Stores                                                              |
| --------------------------------------------------------------------------------------------------------------- | ------------------------------------------------- | ------------------------------------------------------------------- |
| `input` (the default), `text`, `email`, `password`, `search`, `tel`, `url`, `color`, `date`, `datetime`, `time` | [Input](/components/input.md)                     | a string                                                            |
| `number`                                                                                                        | [Input](/components/input.md), `type="number"`    | a number, or `null` while empty                                     |
| `currency`                                                                                                      | Formwright's currency control, as Joinery's Input | a number, shown in `@currency` and `@locale`, or `null` while empty |
| `textarea`                                                                                                      | [Textarea](/components/textarea.md)               | a string                                                            |
| `select`                                                                                                        | [Select](/components/select.md)                   | the option (or its key, `@storeKey`), or `null`                     |
| `native-select`                                                                                                 | [Native Select](/components/native-select.md)     | the option, or `null`                                               |
| `combobox`                                                                                                      | [Combobox](/components/combobox.md)               | the option, or `null`                                               |
| `checkbox`                                                                                                      | [Checkbox](/components/checkbox.md)               | `true` or `false`                                                   |
| `checkbox-group`                                                                                                | a [Checkbox](/components/checkbox.md) per option  | the options checked                                                 |
| `radio`                                                                                                         | [Radio Group](/components/radio-group.md)         | the option chosen                                                   |
| `switch`                                                                                                        | [Switch](/components/switch.md)                   | `true` or `false`                                                   |
| `toggle`                                                                                                        | [Toggle](/components/toggle.md)                   | `true` (pressed) or `false`                                         |
| `toggle-group`                                                                                                  | [Toggle Group](/components/toggle-group.md)       | the option pressed (or `null`), or a list of them                   |
| `slider`, `range`                                                                                               | [Slider](/components/slider.md)                   | a number, or a list for a range                                     |
| `rating`                                                                                                        | [Rating](/components/rating.md)                   | the rating, a number, or `null` for none                            |
| `input-otp`                                                                                                     | [Input OTP](/components/input-otp.md)             | the code, a string                                                  |
| `date-picker`                                                                                                   | [Date Picker](/components/date-picker.md)         | a `Date`, or `null`                                                 |

Formwright's own names render Joinery's component in place of Formwright's. These names are
`input` and its types, `number`, `textarea`, `currency`, `select`, `checkbox`, `checkbox-group`,
`radio` and `range`. To keep one of Formwright's, leave it out:

```ts
setupJoineryForms({ except: ['select'] }) // or registerJoineryControls({ only: [...] })
```

## Types

The package declares each name for Glint, in Formwright's `FormwrightControls` and
`FormwrightChoiceControls`. So Glint checks a field against Joinery's component of that name: its
path and its arguments. For example, `<field.Control @rows={{6}} />` is correct on a `textarea`
field, and an error on an `input` field.

A path must hold what its control stores. Some controls store `null`: `number`, `currency`,
`select`, `native-select`, `combobox`, `rating`, `date-picker` and a `toggle-group` on a path that
is not a list. Type their paths to hold it:

```ts
class Settings {
  @tracked seats: number | null = 2
  @tracked language: string | null = null
}
```

A name that `except` leaves out keeps the type of Joinery's control. A control that the app picks
at runtime (`@control={{this.type}}`) needs a loose model, such as `Record<string, unknown>`.

The package also exports each control (`SelectControl`, `SwitchControl`…), for
`@control={{SelectControl}}` or `registerControl('language', SelectControl)`. `joineryControls`
lists them by name. A control takes the field's arguments (`@options`, `@optionKey`,
`@optionLabel`, `@storeKey`, `@placeholder`, `@min`, `@max`, `@step`, `@maxLength`, `@disabled`,
`@readonly`, `@required`). It takes its own arguments through the field's block,
`<field.Control @variant="card" />`.

Attributes on `field.Control` go on the control's focusable element. That is an input, a select's
trigger, a combobox's input or a date picker's button. Some controls have several focusable
elements: a radio group, checkbox group, toggle group, slider or rating. On these, the attributes go
on the element around them. That element is the Radio Group's or Toggle Group's root, the
checkboxes' `FieldGroup`, or the Slider's or Rating's root.

The [Forms](/formwright/forms.md) page shows the input, textarea, select, checkbox, checkbox
group, radio group and switch. Each is in one of upstream's forms. Joinery's other inputs follow.

## Slider

A `slider` field stores a number. A `range` field, or a slider whose value is a list, stores one
number for each thumb. `@min`, `@max` (0 to 100 by default) and `@step` set its limits. A
`<label>` cannot name a `role="slider"`, so each thumb gets its name from the field's label
(`Price, Minimum`).

The thumbs take the focus, so each thumb gets what a field gives its control. The hint and errors
describe it (`aria-describedby`), and it is `aria-invalid` while the field is invalid. The first
thumb has the field's id, so a failed submit focuses it. Attributes on `field.Control` go on the
Slider's root, so a class can set its size.

<Example @name="formwright-slider" @title="Slider" />

| Argument         | On `field.Control`                       |
| ---------------- | ---------------------------------------- |
| `@orientation`   | `horizontal` (the default) or `vertical` |
| `@onValueCommit` | Called once a drag or a key press ends   |

## Rating

A `rating` field stores the rating picked, or `null` for none. The rating is a number from
`@step` (1 by default; `0.5` gives half stars) to `@max` (5 by default). If you pick the rating
that is already picked, the field clears it. Each star is a native radio, so the arrow keys move
between the stars and pick. The stars are one tab stop.

A `<label>` cannot name the Rating's `<fieldset role="radiogroup">`. Thus, the group gets its name
from the field's label (`aria-label`). It is the field's one group: the field is a `Field`, not a
`FieldSet` around a second, unnamed group.

The radios take the focus, so each radio gets what a field gives its control. The hint and errors
describe it, and it is `aria-invalid` while the field is invalid. A failed submit focuses the
first radio. When read-only, the stars show the rating and take the focus, but you cannot change
the rating (`aria-readonly`). Attributes on `field.Control` go on the Rating's root.

<Example @name="formwright-rating" @title="Rating" />

| Argument     | On `field.Control`                                                |
| ------------ | ----------------------------------------------------------------- |
| `@size`      | `sm` (16px stars), `default` (20px) or `lg` (24px), as Rating's   |
| `@icon`      | The star: a `lucide` icon (lucide's `Star` by default)            |
| `@itemLabel` | Each star's name for assistive technology: `(value) => '3 stars'` |

## Toggle Group and Toggle

A `toggle-group` field stores the option pressed. When its value is a list (or with
`@multiple`), it stores the options pressed. It is a group control, so its field is a `FieldSet`,
and its legend names the group. A `toggle` field stores whether it is pressed, and shows its block
(or its label). With a block, each toggle group item gets its name from its option's label. Thus,
an item with only an icon has a name.

<Example @name="formwright-toggle-group" @title="Toggle Group" />

| Argument                                        | On `field.Control`                    |
| ----------------------------------------------- | ------------------------------------- |
| `@multiple`                                     | Toggle group: several pressed at once |
| `@variant`, `@size`, `@spacing`, `@orientation` | As Toggle Group's and Toggle's        |

## Input OTP

An `input-otp` field stores the code, in `@maxLength` slots (6 by default). `@groups` splits the
slots with a separator (`(array 3 3)`). `@pattern` limits what they take
(`REGEXP_ONLY_DIGITS`). A block lays them out with Input OTP's own parts.

<Example @name="formwright-input-otp" @title="Input OTP" />

## Combobox

A `combobox` field filters its `@options` by label as you type, and stores the one chosen. A
block on `field.Control` writes each item, given its option. The label still filters the list
and shows in the input.

<Example @name="formwright-combobox" @title="Combobox" />

| Argument     | On `field.Control`                                         |
| ------------ | ---------------------------------------------------------- |
| `@emptyText` | What the list says when nothing matches: `No items found.` |
| `@showClear` | Shows a button that clears the choice                      |

## Date Picker

A `date-picker` field is upstream's Date Picker, an outline Button that opens a Popover with a
Calendar. It stores the day picked, a `Date` at local midnight, and closes. Its button writes
the date as Intl's long date in the field's `@locale`. If you do not give a locale, it uses the
app's [translator](/internationalization/index.md)'s locale. With no date, the button shows
`Pick a date` in the translator's words.

<Example @name="formwright-date-picker" @title="Date Picker" />

| Argument                   | On `field.Control`                                       |
| -------------------------- | -------------------------------------------------------- |
| `@formatDate`              | How the button writes the date: `(date) => string`       |
| `@disabledDays`            | The days that nobody can pick, as Calendar's `@disabled` |
| `@captionLayout`           | `dropdown` picks the month and year from lists           |
| `@startMonth`, `@endMonth` | The months the calendar shows                            |

## Native Select, Number and Currency

A `native-select` field is a native `<select>` of its `@options`, after an empty option that
shows `@placeholder`. A block on `field.Control` writes the text of each option. `number` stores a number. `currency` is Formwright's own control, which
Joinery's Input draws. It stores a number and shows it formatted in `@currency` and `@locale`. If
you do not give a locale, it uses the app's translator's locale.

<Example @name="formwright-native-select" @title="Native Select" />

## Input and Textarea in an Input Group

With the group's parts, `@group`, the input and textarea controls render as an
[Input Group](/components/input-group.md)'s own controls. The group's focus and invalid rings then
go around the whole group. The [demo](/formwright/forms.md#demo)'s count and the
[array](/formwright/forms.md#array-fields)'s remove button show this.

A textarea field's `@showCount` does this for you. Formwright's own textarea shows that argument
as a count after it. Here, the textarea goes in an Input Group, with its length (and
`@maxLength`) in an addon under it. The addon announces the length as it changes
(`aria-live="polite"`, and Formwright's `data-test-fw-count`).

| Argument        | On `field.Control`                                                  |
| --------------- | ------------------------------------------------------------------- |
| `@group`        | The parts an `<InputGroup>` yields                                  |
| `@autocomplete` | The control's `autocomplete` (`username`, `email`, `new-password`…) |
| `@rows`         | A textarea's `rows`                                                 |

## Select, Radio Group and Checkbox Group

| Argument             | Control                             | On `field.Control`                                                              |
| -------------------- | ----------------------------------- | ------------------------------------------------------------------------------- |
| `@position`          | `select`                            | `item-aligned` (the default) or `popper`                                        |
| `@size`              | `select`, `native-select`, `switch` | The component's `@size`                                                         |
| a block              | `select`                            | The items, with the Select's parts (`s.Item`, `s.Separator`)                    |
| a block              | `radio`, `checkbox-group`           | Each choice: `option.Title` and `option.Description`, then the option           |
| a block              | `combobox`, `native-select`         | Each item or option, given the option                                           |
| `@variant`           | `radio`                             | `list` (the default) or `card`                                                  |
| `@optionDescription` | `radio`, `checkbox-group`           | Without a block, each option's description: a key or a function (`description`) |

## Not here

Joinery has opt-in add-ons on Formwright's libraries: File Upload, Rich Text Editor, Power
Calendar, Masked Input and Phone Input. This package does not register them as controls.
Formwright's own add-on packages already offer each. Also, this package takes no dependency on
Joinery's add-ons.

This package also does not register one of Joinery's own inputs, **FileDrop**. It keeps no value.
It gives the dropped or picked files to `@onFiles`, and shows nothing of them. Its root is the
`<label>` of its own hidden file input, which a field's label would repeat. A control must keep
the files and list them, as Joinery's File Upload add-on does. Formwright's own file-upload add-on
is the Formwright control for that.

## Upstream

shadcn/ui has no such controls. Its forms write each Joinery component into a `Controller` by
hand. See [Forms](/formwright/forms.md).
