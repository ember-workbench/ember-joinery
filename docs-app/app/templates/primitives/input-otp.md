# Input OTP

A one-time code field, as the [input-otp](https://input-otp.rodz.dev) library under shadcn's
Input OTP has it. One invisible native `<input>` lies over slots that you render from the state
that it yields. It also covers ember-primitives' `OTP`. It has no styles. The styled [Input
OTP](/components/input-otp.md) uses it.

<Example @name="input-otp-headless" @title="A code field of your own" />

## Usage

```gts
import { InputOTP, REGEXP_ONLY_DIGITS } from '@ember-joinery/primitives/input-otp'

<template>
  <label for="code">Code</label>
  <InputOTP
    id="code"
    @maxLength={{6}}
    @pattern={{REGEXP_ONLY_DIGITS}}
    @onComplete={{this.verify}}
    @containerClass="my-slots"
    as |otp|
  >
    {{#each otp.slots as |slot|}}
      <otp.Slot @index={{slot.index}} class="my-slot" as |s|>
        {{s.char}}
        {{#if s.hasFakeCaret}}<span class="my-caret"></span>{{/if}}
      </otp.Slot>
    {{/each}}
  </InputOTP>
</template>
```

- **One input.** The code is in one `<input autocomplete="one-time-code" inputmode="numeric">`
  over the slots, with no colour of its own. Thus the browser types, deletes, pastes and
  autofills it. A form submits it under its `name`, and a screen reader hears one field. Its
  attributes are yours: `id`, `name`, `disabled`, `required`, `aria-*`, listeners.
- **The selection.** As input-otp does, it keeps the selection on one character. A caret inside
  the code selects the character after it, or before it when the caret moves back. Thus what you
  type replaces that character. A caret after the last character stays there, so you can add
  one. The slot that it is on is active (`isActive`, and `data-active="true"` on `otp.Slot`).
  Draw a caret in an empty active slot (`hasFakeCaret`).
- **State.** Pass `@value` with `@onValueChange` to control the code, or start it with
  `@defaultValue`. `@onComplete` gets the code when it becomes complete, whoever completed it. A
  form reset puts back the code that it started with.
- **What it takes.** `@pattern` is a `RegExp` or its source: `REGEXP_ONLY_DIGITS`,
  `REGEXP_ONLY_CHARS`, `REGEXP_ONLY_DIGITS_AND_CHARS`. It refuses any change that would leave a
  code that it does not match. It also sets the input's `pattern`, so a form checks it.
- **Paste and autofill.** Every paste goes through `@pasteTransformer` into the selection, cut
  to `@maxLength`. If the pattern refuses it, the input refuses the whole paste. An `input`
  event follows. When the browser autofills a code that it received, it fills the input in one
  step, cut to length.
- **Its name.** If it has no `<label>`, `aria-label` or `aria-labelledby` when it renders, its
  name is `@label` (`One-time password`).

## From ember-primitives

ember-primitives' `OTP` is a form around `OTPInput`, a fieldset with one input for each
character:
`<OTP @onSubmit={{this.verify}} @autoSubmit={{true}} as |o|><o.Input /><o.Submit /></OTP>`.
Joinery's is input-otp's single input, which every style sheet styles. It covers the same
features:

| ember-primitives                      | Joinery                                                                               |
| ------------------------------------- | ------------------------------------------------------------------------------------- |
| `@length` (default 6)                 | `@maxLength`                                                                          |
| `@onChange({ code, complete })`       | `@onValueChange(code)`, `@onComplete(code)`, and the yielded `isComplete`             |
| A field per character, from the block | A slot per character, from the yielded `slots`                                        |
| `@labelFn` (a label per field)        | `@label`, or your own `<label>`: there is one field                                   |
| Pasting splits the code across fields | Pasting fills the code from the selection, through `@pasteTransformer`                |
| Autofill into the first field         | Autofill into the one input                                                           |
| `<OTP @onSubmit>` with `{ code }`     | Your own `<form>`: the code submits under the input's `name`                          |
| `@autoSubmit`                         | `@autoSubmit` (`requestSubmit()` on the input's form)                                 |
| `o.Submit`, `o.Reset`                 | Your form's own `type="submit"` and `type="reset"` buttons; a reset restores the code |
| `disabled` on the fieldset            | `disabled` on the input                                                               |
| `fillOTP(code, selector?)`            | `fillOTP(code, within?)` from `@ember-joinery/test-support`                           |

## API

| Argument                       | Type                            | Default             | What it does                                                                                                   |
| ------------------------------ | ------------------------------- | ------------------- | -------------------------------------------------------------------------------------------------------------- |
| `@maxLength`                   | `number`                        |                     | How many characters the code has (required)                                                                    |
| `@value`                       | `string`                        |                     | The code, controlled                                                                                           |
| `@defaultValue`                | `string`                        |                     | The first code, uncontrolled                                                                                   |
| `@onValueChange`               | `(value) => void`               |                     | Called with each new code                                                                                      |
| `@onComplete`                  | `(value) => void`               |                     | Called with the code when it becomes complete                                                                  |
| `@pattern`                     | `string \| RegExp`              |                     | What the code may hold                                                                                         |
| `@pasteTransformer`            | `(pasted) => string`            |                     | Turns pasted text into the code to insert                                                                      |
| `@placeholder`                 | `string`                        |                     | A character per slot while it is empty (`aria-placeholder` too)                                                |
| `@autoSubmit`                  | `boolean`                       | `false`             | Submits the form when the code is complete                                                                     |
| `@label`                       | `string`                        | `One-time password` | Its name when nothing else names it                                                                            |
| `@textAlign`                   | `'left' \| 'center' \| 'right'` | `left`              | Where the input's invisible text sits                                                                          |
| `@pushPasswordManagerStrategy` | `'increase-width' \| 'none'`    | `increase-width`    | The focused input reaches 40px past the slots' inline end, where there is room, for a password manager's badge |
| `@containerClass`              | `string`                        |                     | Classes for the container                                                                                      |
| `@name`                        | `string`                        |                     | Its name, for `InputOTPHarness` (`data-test-jn-name`)                                                          |

It yields `{ slots, Slot, value, isComplete, isFocused, isHovering }`. Each slot is
`{ index, char, placeholderChar, isActive, hasFakeCaret }`. `Slot` takes `@index`. It renders a
`<div data-active>` (or `@as`) with its character, or yields the slot to a block of yours.

The container has `data-input-otp-container` and `data-test-jn="input-otp"`. The input has
`data-input-otp` and `data-test-jn-part="input"`. A slot has `data-test-jn-part="slot"`, and its
index as `data-test-jn-value`.

Right to left, the slots run from the right. There, it turns the arrow keys round (`ArrowLeft`
selects the next character), which input-otp leaves to the browser. Its styles go through the
CSSOM. Its few shared rules, for the selection and autofill colours, go into an adopted style
sheet. Thus a strict Content Security Policy allows them.

## Accessibility

One `<input>` holds the code, so assistive technology reads one field. The slots only show the
code. Name it with a label. Mark an error with `aria-invalid="true"` and `aria-describedby` on
it.

## Testing

```ts
import { InputOTPHarness } from '@ember-joinery/test-support'

const code = new InputOTPHarness()
await code.typeIn('12')
await code.paste('3456')
await code.read('isComplete').should.be.true()
```

The [Input OTP](/components/input-otp.md#testing) page lists its members.
