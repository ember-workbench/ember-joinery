# Switch

A control that turns something on and off, as Radix's `Switch`: a `<button role="switch">` with
`aria-checked` and `data-state`. You can control it, or leave it to keep its own value. It
yields its thumb for you to render, style and fill. It also covers ember-primitives' `Switch`.
It has no styles. The styled [Switch](/components/switch.md) uses it.

<Example @name="switch-headless" @title="A switch of your own" />

## Usage

```gts
import { Switch } from '@ember-joinery/primitives/switch'

<template>
  <Switch
    id="wifi"
    @checked={{this.wifi}}
    @onCheckedChange={{this.setWifi}}
    class="my-switch"
    as |control|
  >
    <control.Thumb class="my-thumb">{{if control.isChecked "on" "off"}}</control.Thumb>
  </Switch>
  <label for="wifi">Wi-Fi</label>
</template>
```

- **State.** Pass `@checked` with `@onCheckedChange` to control it, or start it with
  `@defaultChecked`. A click, Space or Enter turns it on or off.
- **The thumb.** `control.Thumb` is a `<span>` with the switch's `data-state` and
  `data-disabled`, so CSS can slide it. Render it where you like, put anything inside it, or
  leave it out.
- **Forms.** In a form, it renders a hidden native checkbox beside it, as Radix's does. The
  checkbox repeats the `name`, `value` (default `on`) and `form` attributes that you give the
  switch. Thus the form submits it, checks `@required`, and gets `input` and `change`.

## From ember-primitives

ember-primitives' `Switch` wraps a native checkbox and a label:
`<Switch @checked={{x}} @onChange={{fn}} as |s|><s.Control /><s.Label>Wi-Fi</s.Label></Switch>`.
Joinery's is Radix's, which every style sheet styles, and it covers the same. It yields
`isChecked` under the same name, and the switch itself is the control. Where ember-primitives
wires `s.Label`, tie a label to the switch with `id` and `for` (or put it inside one).
`@checked` with `@onCheckedChange` (or `@defaultChecked`) does what `@checked` with `@onChange`
did. In a form, it submits a native checkbox's value, as ember-primitives' does.

## API

| Argument           | Type                | Default  | What it does                                        |
| ------------------ | ------------------- | -------- | --------------------------------------------------- |
| `@checked`         | `boolean`           |          | The state, controlled                               |
| `@defaultChecked`  | `boolean`           | `false`  | The first state, uncontrolled                       |
| `@onCheckedChange` | `(checked) => void` |          | Called with each state the user asks for            |
| `@disabled`        | `boolean`           | `false`  | Whether it cannot be changed                        |
| `@required`        | `boolean`           | `false`  | Whether a form needs it on                          |
| `@as`              | tag name            | `button` | The tag to render                                   |
| `@name`            | `string`            |          | Its name, for `SwitchHarness` (`data-test-jn-name`) |

It yields `{ Thumb, isChecked }`, and `Thumb` takes `@as`. The root renders `role="switch"`,
`aria-checked`, `aria-required`, `data-state`, `data-disabled` and `data-test-jn="switch"`. The
thumb renders `data-state`, `data-disabled` and `data-test-jn-part="thumb"`.

## Accessibility

Name it with a label (`for`, or around it), `aria-label` or `aria-labelledby`. Keep it a
`<button>`, because a button takes focus and turns Space (and Enter) into a click. If you use
`@as` for another tag, add `tabindex="0"` and handle those keys yourself.

## Testing

```ts
import { SwitchHarness } from '@ember-joinery/test-support'

const wifi = new SwitchHarness()
await wifi.toggle()
await wifi.read('isChecked').should.be.true()
```

The [Switch](/components/switch.md#testing) page lists its members.
