# Label

A label for a control, as Radix's `Label`. It is a native `<label>`, which names its control and
passes it a click. A double click does not select its text. It has no styles. The styled
[Label](/components/label.md) uses it.

<Example @name="label-headless" @title="A label for an input" />

## Usage

```gts
import { on } from '@ember/modifier'
import { Label, preventLabelSelection } from '@ember-joinery/primitives/label'

<template>
  <Label for="email">Your email address</Label>
  <input id="email" type="email" />

  {{! the behaviour on an element of your own }}
  <span id="volume-label" {{on "mousedown" preventLabelSelection}}>Volume</span>
</template>
```

`preventLabelSelection` is Radix Label's one behaviour, as a `mousedown` listener. It prevents
the second press of a double click on the label's text, so the text is not selected. It leaves
alone a press on a control inside the label (`button`, `input`, `select`, `textarea`). Your own
`mousedown` listeners on a `Label` run first. A listener that calls `preventDefault()` has
already done its work.

## API

| Argument | Type     | Default | What it does                                       |
| -------- | -------- | ------- | -------------------------------------------------- |
| `@as`    | tag name | `label` | The tag to render                                  |
| `@name`  | `string` |         | Its name, for `LabelHarness` (`data-test-jn-name`) |

It yields its block and takes attributes, `for` among them.

## Accessibility

Tie the label to its control with `for`, or put the control inside it. Then the label's text
names the control. With `@as` (anything but a `<label>`), name the control with
`aria-labelledby` instead.

## Testing

```ts
import { LabelHarness } from '@ember-joinery/test-support'

const email = new LabelHarness()
email.text // 'Your email address'
email.control // the <input> it names
await email.click() // focuses it
```
