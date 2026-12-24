# Checkbox

A control that the user checks and unchecks, as Radix's `Checkbox`. It is a
`<button role="checkbox">` with `aria-checked` and `data-state`. It can be controlled or not. It
has an indeterminate state, and a mark that renders while it is checked. It has no styles. The
styled [Checkbox](/components/checkbox.md) uses it.

<Example @name="checkbox-headless" @title="A checkbox of your own" />

## Usage

```gts
import { Checkbox } from '@ember-joinery/primitives/checkbox'

<template>
  <Checkbox
    id="terms"
    @checked={{this.terms}}
    @onCheckedChange={{this.setTerms}}
    class="my-checkbox"
    as |checkbox|
  >
    <checkbox.Indicator class="my-mark">
      {{if checkbox.isIndeterminate "–" "✓"}}
    </checkbox.Indicator>
  </Checkbox>
  <label for="terms">Accept terms and conditions</label>
</template>
```

- **State.** `@checked` is `true`, `false` or `'indeterminate'`. Pass it with `@onCheckedChange`
  to control it. Or start it with `@defaultChecked`, and let the checkbox keep its own state. A
  click toggles it, and so does Space, which the browser turns into a click on a button. A click
  makes an indeterminate checkbox checked. Enter does nothing, as on a native checkbox.
- **The mark.** `checkbox.Indicator` renders a `<span>` with the same `data-state` while the
  checkbox is checked or indeterminate. It stays through an exit animation on that state, as
  Radix's `Presence` does. `@forceMount` keeps it rendered, so you can animate it yourself.
- **Forms.** In a form, it renders a hidden native checkbox beside it, as Radix's does. That
  input repeats the `name`, `value` (default `on`) and `form` attributes that you give the
  checkbox. Thus the form submits it and checks `@required`. The form also gets `input` and
  `change` events when it changes. A form reset puts the checkbox back to its first state.
- A listener of your own that calls `event.preventDefault()` on `click` keeps the state as it
  is.

## API

| Argument           | Type                         | Default  | What it does                                          |
| ------------------ | ---------------------------- | -------- | ----------------------------------------------------- |
| `@checked`         | `boolean \| "indeterminate"` |          | The state, controlled                                 |
| `@defaultChecked`  | `boolean \| "indeterminate"` | `false`  | The first state, uncontrolled                         |
| `@onCheckedChange` | `(checked) => void`          |          | Called with each state the user asks for              |
| `@disabled`        | `boolean`                    | `false`  | Whether it cannot be changed                          |
| `@required`        | `boolean`                    | `false`  | Whether a form needs it checked                       |
| `@as`              | tag name                     | `button` | The tag to render                                     |
| `@name`            | `string`                     |          | Its name, for `CheckboxHarness` (`data-test-jn-name`) |

It yields `{ Indicator, checked, isChecked, isIndeterminate }`. `Indicator` takes `@as` and
`@forceMount`. The root renders `role="checkbox"`, `aria-checked` (`mixed` while indeterminate),
`aria-required`, `data-state` (`checked`, `unchecked` or `indeterminate`), `data-disabled` and
`data-test-jn="checkbox"`. The mark renders `data-state`, `data-disabled` and
`data-test-jn-part="indicator"`. `CheckedState` is the type of its state.

## Accessibility

Name it with a label (`for`, or around it), `aria-label` or `aria-labelledby`. Keep it a
`<button>`, because a button takes focus and turns Space into a click. If `@as` gives another
tag, give it `tabindex="0"`. Then handle Space yourself.

## Testing

```ts
import { CheckboxHarness } from '@ember-joinery/test-support'

const terms = new CheckboxHarness()
await terms.check()
await terms.read('isChecked').should.be.true()
```

The [Checkbox](/components/checkbox.md#testing) page lists its members.
