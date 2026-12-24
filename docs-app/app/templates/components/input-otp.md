# Input OTP

An accessible one-time password field that supports copy and paste.

<Example @name="input-otp-demo" @title="Input OTP" />

## About

Upstream's Input OTP uses [input-otp](https://github.com/guilhermerodz/input-otp) by
[@guilherme_rodz](https://twitter.com/guilherme_rodz). Joinery's uses its own port of that library,
the [Input OTP primitive](/primitives/input-otp.md), which also covers ember-primitives' `OTP`. The
primitive is one native `<input>`, invisible, over the slots. So typing, deletion, paste, forms and
the autofill of a sent code all work as on any input.

## Installation

```bash
pnpm add @ember-joinery/ember
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add input-otp
```

It also copies the components that it uses: Icon.

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { InputOTP } from '@ember-joinery/ember'
```

## Usage

```gts
<InputOTP @maxLength={{6}} as |otp|>
  <otp.Group>
    <otp.Slot @index={{0}} />
    <otp.Slot @index={{1}} />
    <otp.Slot @index={{2}} />
  </otp.Group>
  <otp.Separator />
  <otp.Group>
    <otp.Slot @index={{3}} />
    <otp.Slot @index={{4}} />
    <otp.Slot @index={{5}} />
  </otp.Group>
</InputOTP>
```

## Composition

Use the following composition to build an `InputOTP`:

```text
InputOTP
├── otp.Group
│   ├── otp.Slot
│   ├── otp.Slot
│   └── otp.Slot
├── otp.Separator
├── otp.Group
│   ├── otp.Slot
│   ├── otp.Slot
│   └── otp.Slot
├── otp.Separator
└── otp.Group
    ├── otp.Slot
    └── otp.Slot
```

## Pattern

Use the `@pattern` argument to define a custom pattern for the OTP input.

```gts
import { InputOTP, REGEXP_ONLY_DIGITS_AND_CHARS } from '@ember-joinery/ember'

<template>
  <InputOTP @maxLength={{6}} @pattern={{REGEXP_ONLY_DIGITS_AND_CHARS}} as |otp|>
    ...
  </InputOTP>
</template>
```

<Example @name="input-otp-pattern" @title="Pattern" />

## Separator

Use `otp.Separator` to add a separator between input groups.

<Example @name="input-otp-separator" @title="Separator" />

## Disabled

Use the `disabled` attribute to disable the input.

<Example @name="input-otp-disabled" @title="Disabled" />

## Controlled

Use the `@value` and `@onValueChange` arguments to control the input value.

<Example @name="input-otp-controlled" @title="Controlled" />

## Invalid

Use `aria-invalid="true"` on the slots to show an error state.

<Example @name="input-otp-invalid" @title="Invalid" />

## Four Digits

A common pattern for PIN codes. This uses the `@pattern={{REGEXP_ONLY_DIGITS}}` argument.

<Example @name="input-otp-four-digits" @title="Four Digits" />

## Alphanumeric

Use `REGEXP_ONLY_DIGITS_AND_CHARS` to accept both letters and numbers.

<Example @name="input-otp-alphanumeric" @title="Alphanumeric" />

## Form

<Example @name="input-otp-form" @title="Form" />

## RTL

Joinery's styles use logical properties. Inside an element with `dir="rtl"`, the slots run from
right to left (see [Direction](/primitives/direction.md)). The rounded ends of each group follow.

The arrow keys follow the slots: `ArrowLeft` selects the next character, on the left, and
`ArrowRight` the one before. input-otp leaves the arrows to the browser. The browser moves through
the code as a left-to-right run of digits. In slots that run right to left, that is the wrong
direction.

<Example @name="input-otp-rtl" @title="RTL" @dir="rtl" />

## API Reference

### InputOTP

| Argument                       | Type                            | Default             | What it does                                                                                |
| ------------------------------ | ------------------------------- | ------------------- | ------------------------------------------------------------------------------------------- |
| `@maxLength`                   | `number`                        |                     | How many characters the code has (required)                                                 |
| `@value`                       | `string`                        |                     | The code, when you control it: it shows it, and a change goes to `@onValueChange`           |
| `@defaultValue`                | `string`                        |                     | The code it starts with when you do not control it                                          |
| `@onValueChange`               | `(value: string) => void`       |                     | Called with each new code, controlled or not (upstream's `onChange`)                        |
| `@onComplete`                  | `(value: string) => void`       |                     | Called with the code when it becomes complete                                               |
| `@pattern`                     | `string \| RegExp`              |                     | What the code can hold: it refuses a change that does not match                             |
| `@pasteTransformer`            | `(pasted: string) => string`    |                     | Turns pasted text into the code to insert (for example, to strip dashes)                    |
| `@placeholder`                 | `string`                        |                     | A character per slot while the code is empty, yielded as `slot.placeholderChar`             |
| `@autoSubmit`                  | `boolean`                       | `false`             | Submits its form as soon as the code is complete, as ember-primitives' does                 |
| `@label`                       | `string`                        | `One-time password` | Its name, when nothing else names it; if you give it, it always names the input             |
| `@textAlign`                   | `'left' \| 'center' \| 'right'` | `left`              | Where the input's (invisible) text sits                                                     |
| `@pushPasswordManagerStrategy` | `'increase-width' \| 'none'`    | `increase-width`    | Lets the focused input reach 40px past the slots' inline end for a password manager's badge |
| `@containerClass`              | `string`                        |                     | Classes for the container around the slots (upstream's `containerClassName`)                |
| `@name`                        | `string`                        |                     | Its name, for `InputOTPHarness` (`data-test-jn-name`); the form field's is `name`           |

Its attributes go on its `<input>`, as upstream's props do. They include `id`, `name`, `disabled`,
`required`, `inputmode` (`numeric` unless you give another), `autocomplete` (`one-time-code`),
`aria-*` and listeners. `REGEXP_ONLY_DIGITS`, `REGEXP_ONLY_CHARS` and `REGEXP_ONLY_DIGITS_AND_CHARS`
come from `@ember-joinery/ember` too.

It yields `otp`:

| Member           | What it is                                                                                              |
| ---------------- | ------------------------------------------------------------------------------------------------------- |
| `otp.Group`      | A row of slots drawn as one field (`@as` for another tag)                                               |
| `otp.Slot`       | One character's box: `@index`, from 0 (`@as` for another tag). Mark an error with `aria-invalid="true"` |
| `otp.Separator`  | What goes between groups, a minus sign; `@icon` draws another lucide icon (`@as` for another tag)       |
| `otp.group`      | A modifier that makes your own element a group                                                          |
| `otp.separator`  | A modifier that makes your own element a separator (it draws its own content)                           |
| `otp.slots`      | Each slot's state: `index`, `char`, `placeholderChar`, `isActive`, `hasFakeCaret`                       |
| `otp.value`      | The code now                                                                                            |
| `otp.isComplete` | Whether it has all its characters                                                                       |
| `otp.isFocused`  | Whether it has focus                                                                                    |

### Data attributes

| Part      | `class`                  | `data-slot`           | Other                                                                       |
| --------- | ------------------------ | --------------------- | --------------------------------------------------------------------------- |
| Container | `jn-input-otp-container` |                       | `data-input-otp-container`, `data-test-jn="input-otp"`, `data-test-jn-name` |
| Input     | `jn-input-otp-input`     | `input-otp`           | `data-input-otp`, `data-test-jn-part="input"`                               |
| Group     | `jn-input-otp-group`     | `input-otp-group`     | `data-test-jn-part="group"`                                                 |
| Slot      | `jn-input-otp-slot`      | `input-otp-slot`      | `data-active`, `data-test-jn-part="slot"`, `data-test-jn-value` (its index) |
| Caret     | `jn-input-otp-caret`     |                       | `data-test-jn-part="caret"`, around a `jn-input-otp-caret-line`             |
| Separator | `jn-input-otp-separator` | `input-otp-separator` | `role="separator"`, `data-test-jn-part="separator"`                         |

The container is not `jn-input-otp`. Upstream gives that class to its container through
`containerClassName`, but its registry build never resolves it. So on ui.shadcn.com, the
`.jn-input-otp` rule of the style sheets (Nova's `gap-2`) styles nothing. Joinery keeps the class
off to match.

## Keyboard interactions

It is one native text input, so the browser edits it. Joinery keeps the selection on one character,
as input-otp does.

| Key                       | What it does                                                                         |
| ------------------------- | ------------------------------------------------------------------------------------ |
| `Tab`                     | Moves focus to it (the last character selected, or the next empty slot), and past it |
| Typing                    | Replaces the selected character, or adds one, and moves to the next                  |
| `Backspace`               | Deletes the selected character, or the one before the caret                          |
| `Delete`                  | Deletes the selected character                                                       |
| `ArrowLeft`, `ArrowRight` | Select the character before or after; right to left, `ArrowLeft` selects the next    |
| `Home`, `End`             | Go to the first character, or after the last                                         |
| `Ctrl`+`V`, `⌘`+`V`       | Pastes into the selection, through `@pasteTransformer`, cut to `@maxLength`          |

A click puts the caret where it lands in the input's text. If the click focuses the input while the
code is complete, the last character stays selected, as with `Tab`.

input-otp's styles shrink the input's text to a narrow strip to hide it. So the caret goes to one
end of the code, whatever slot the click is over. In left-to-right text, it goes after the code.
That selects the last character or the next empty slot, as on ui.shadcn.com. The arrow keys reach
the other slots.

## Accessibility

- It is one `<input>` with `autocomplete="one-time-code"`. So a screen reader hears one field with
  the code, and a phone offers the code that it received. The slots only show it.
- Name it with a `<label for>` on its `id`, `aria-label` or `aria-labelledby`. With none, it
  names itself `@label`, `One-time password` by default (upstream's examples leave it unnamed).
- `@pattern` sets the input's `pattern` too, so with `required` a form checks the code.
- Mark an error with `aria-invalid="true"` on the slots, as upstream's example does. That rings the
  slots and their group. Put it on the input too (with `aria-describedby` for the message), so
  assistive technology hears it.

## Testing

`InputOTPHarness` from `@ember-joinery/test-support` drives an `<InputOTP>`, or the headless
one. It types, deletes, moves the caret, pastes and autofills as a browser does. A click selects
what Chromium selects for a click at that point (`caretPositionFromPoint`). So with a complete code,
`clickSlot(2)` then `typeIn('7')` replaces the last character, as for a user. To reach another
character, `press` the arrow keys. `fillOTP(code, within?)` is ember-primitives' helper:

```ts
import { InputOTPHarness, fillOTP } from '@ember-joinery/test-support'

const otp = new InputOTPHarness('verification') // <InputOTP @name="verification">
await otp.typeIn('123')
await otp.read('chars').should.eql(['1', '2', '3', '', '', ''])
await otp.read('activeIndex').should.equal(3)
await otp.paste('456')
await otp.read('isComplete').should.be.true()

await fillOTP('123456') // the only InputOTP in the test
```

| Member                                  | What it is                                                                              |
| --------------------------------------- | --------------------------------------------------------------------------------------- |
| `input`                                 | The `<input>` that holds the code                                                       |
| `value`, `maxLength`                    | The code, and how many characters it has                                                |
| `isComplete`                            | Whether it has them all                                                                 |
| `slots`, `slot(index)`                  | The slots, or one by its index                                                          |
| `chars`                                 | What each slot shows (`''` for an empty one)                                            |
| `activeIndexes`, `activeIndex`          | The slots the selection is on, or the first (`null` without focus)                      |
| `hasCaret(index)`                       | Whether that slot draws the caret                                                       |
| `groups`, `separators`                  | Its groups and separators                                                               |
| `label`, `description`                  | The input's accessible name, and what its `aria-describedby` names                      |
| `isDisabled`, `isRequired`, `isFocused` | Its state                                                                               |
| `isInvalid`                             | `aria-invalid` on the input or on any slot                                              |
| `typeIn(text)`                          | Types a key at a time into the selection                                                |
| `press(key)`                            | `Backspace`, `Delete`, `ArrowLeft`, `ArrowRight`, `Home` or `End`                       |
| `clickSlot(index)`                      | Clicks over that slot, and selects what the browser does (the end of the code, usually) |
| `paste(text)`                           | Pastes from the clipboard into the selection                                            |
| `autofill(code)`                        | Fills the whole code in at once, as a browser's autofill does                           |
| `fillIn(code)`, `clear()`               | Replaces the code, or empties it                                                        |
| `focus()`, `blur()`                     | Moves focus to it, or away                                                              |

## Upstream

shadcn/ui's [Input OTP](https://ui.shadcn.com/docs/components/radix/input-otp), from
`apps/v4/registry/bases/radix/ui/input-otp.tsx` at shadcn-ui/ui@8ab2771, in the Nova style, and
the [input-otp](https://input-otp.rodz.dev) library it wraps.
