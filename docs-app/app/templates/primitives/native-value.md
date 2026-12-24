# Native Value

A native control's value, controlled or uncontrolled, as Radix's controls have it. Joinery's
[Input](/components/input.md), [Textarea](/components/textarea.md) and [Native
Select](/components/native-select.md) use it. `{{nativeValue}}` gives any `<input>`,
`<textarea>` or `<select>` of your own the same behaviour.

<Example @name="native-value-form" @title="An input of your own" />

## Usage

```gts
import { nativeValue } from '@ember-joinery/primitives/native-value'

<template>
  <input
    aria-label="Name"
    {{nativeValue value=@value defaultValue=@defaultValue onValueChange=@onValueChange}}
  />
</template>
```

It takes the three arguments of the [controllable state](/primitives/controllable-state.md)
pattern:

| Argument        | What it does                                                                      |
| --------------- | --------------------------------------------------------------------------------- |
| `value`         | Controls the value. While you pass anything but `undefined`, the control shows it |
| `defaultValue`  | The value it starts with when you do not control it                               |
| `onValueChange` | Called with each new value (on `input`), controlled or not                        |

## Controlled

With `value`, the control shows it from the start and whenever it changes. When the user types
or chooses, the control calls `onValueChange`, and then shows `value` again. To take the change,
pass the new value back, or a changed value (a username in lower case). Or leave it to refuse
the change, and the control undoes the change, as in React. While an input method composes text
(Japanese, Chinese, Korean…), the control waits until the composition ends. Thus the composition
is not broken.

## Uncontrolled

Without `value`, the control keeps its own value. It starts from `defaultValue`. Without that,
it starts from what it shows when it is inserted. That is its `value` attribute, or a select's
first or `selected` option. `onValueChange` still gets every change.

## Forms

A form reset puts the control back to the value that it started with, after the browser's own
reset. It then calls `onValueChange` with that value, as Radix's controls do. A reset that a
listener cancels (`event.preventDefault()`) changes nothing.

## Selects and file inputs

- A `<select>` shows its value again whenever its options change. The option of a value can
  render later (an `{{#each}}`, data that loads). The select then chooses the value when the
  option is there. A select with no option for the value keeps the option that it shows, as
  React's does. It does not show an empty value.
- You can only clear a file input's value, because browsers throw an error on anything else.
  Thus it gets only an empty `value`. Read its files from a `change` listener.

## Testing

The harness of the component that uses it reads the element's own value. Thus it works the same,
controlled or not: `InputHarness`, `TextareaHarness` and `NativeSelectHarness` from
`@ember-joinery/test-support`. Test both ways. Leave the value to the control, and check that it
changes. Then control it, check the callback, and check that the control undoes a refused
change.
