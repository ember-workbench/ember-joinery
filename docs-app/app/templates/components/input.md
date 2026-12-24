# Input

A text input for forms and user data entry, with built-in styles and accessibility features.

<Example @name="input-demo" @title="Input" />

## Installation

```bash
pnpm add @ember-joinery/ember
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add input
```

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { Input } from '@ember-joinery/ember'
```

## Usage

```gts
<Input />
```

It renders a native `<input>`, so `type`, `placeholder`, `name`, `disabled`, `required`,
`aria-*` and listeners go on it as attributes. Its value is yours to control, or its own:

```gts
<Input @value={{this.email}} @onValueChange={{this.setEmail}} type="email" />
<Input @defaultValue="Ada" name="first-name" />
```

## Basic

<Example @name="input-basic" @title="Basic" />

## Field

Use `Field`, `FieldLabel`, and `FieldDescription` to create an input with a label and
description (see [Field](/components/field.md)).

<Example @name="input-field" @title="Field" />

## Field Group

Use `FieldGroup` to show multiple `Field` blocks and to build forms.

<Example @name="input-fieldgroup" @title="Field Group" />

## Disabled

Use the `disabled` attribute to disable the input. To style the disabled state, give the
`Field` component `@disabled={{true}}` (upstream's `data-disabled`).

<Example @name="input-disabled" @title="Disabled" />

## Invalid

Use the `aria-invalid` attribute to mark the input as invalid. To style the invalid state, give
the `Field` component `@invalid={{true}}` (upstream's `data-invalid`).

<Example @name="input-invalid" @title="Invalid" />

Give it the value `"true"`. React renders upstream's bare `aria-invalid` as `"true"`. But in a
template, a bare `aria-invalid` is empty, which ARIA reads as false.

## File

Use `type="file"` to create a file input.

<Example @name="input-file" @title="File" />

Listen for the files with `{{on "change"}}`. Then read `event.target.files`. `@onValueChange` hears
only the browser's `C:\fakepath\…` string. `@value` can only clear a file input.

## Inline

Use `Field` with `orientation="horizontal"` to create an inline input. Pair it with
[`Button`](/components/button.md) to create a search input with a button.

<Example @name="input-inline" @title="Inline" />

## Grid

Use a grid layout to place multiple inputs side by side.

<Example @name="input-grid" @title="Grid" />

## Required

Use the `required` attribute to indicate required inputs.

<Example @name="input-required" @title="Required" />

## Badge

Use [`Badge`](/components/badge.md) in the label to highlight a recommended field.

<Example @name="input-badge" @title="Badge" />

## Input Group

To add icons, text, or buttons inside an input, use the `InputGroup` component. See the
[Input Group](/components/input-group.md) component for more examples.

<Example @name="input-input-group" @title="Input Group" />

## Button Group

To add buttons to an input, use the `ButtonGroup` component. See the
[Button Group](/components/button-group.md) component for more examples.

<Example @name="input-button-group" @title="Button Group" />

## Form

A full form example with multiple inputs, a select, and a button.

<Example @name="input-form" @title="Form" />

## RTL

Joinery's styles use logical properties. Inside an element with `dir="rtl"`, an input lays out from
right to left (see [Direction](/primitives/direction.md)).

<Example @name="input-rtl" @title="RTL" @dir="rtl" />

## Controlled

Joinery's own section: upstream's Input is a plain `<input>`, so it leaves the value to React.
Joinery's takes Radix's pattern. Pass `@value` and `@onValueChange` to own the value. The input
shows `@value`, tells you each change, and shows whatever you pass back. So you can change a value
as the user types it, or refuse it. Here the example keeps the username lower case, without spaces:

<Example @name="input-controlled" @title="Controlled" />

```gts
import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { Input } from '@ember-joinery/ember'

export default class Username extends Component {
  @tracked username = 'ada'

  setUsername = (value: string) => (this.username = value.toLowerCase().replace(/\s+/g, ''))

  <template>
    <Input @value={{this.username}} @onValueChange={{this.setUsername}} aria-label="Username" />
  </template>
}
```

Leave `@value` out, and the input keeps its own value, starting from `@defaultValue`.
`@onValueChange` still hears each change. Either way, a form reset restores the value that the input
started with, and tells `@onValueChange`. The behaviour is the
[Native Value](/primitives/native-value.md) primitive, which works on any input of your own.

## API Reference

### Input

| Argument         | Type                      | Default | What it does                                                                              |
| ---------------- | ------------------------- | ------- | ----------------------------------------------------------------------------------------- |
| `@value`         | `string`                  |         | The value, when you control it: the input shows it, and a change goes to `@onValueChange` |
| `@onValueChange` | `(value: string) => void` |         | Called with each new value (on `input`), controlled or not                                |
| `@defaultValue`  | `string`                  |         | The value it starts with when you do not control it                                       |
| `@name`          | `string`                  |         | Its name, for `InputHarness` (`data-test-jn-name`); the form field's is `name`            |

It yields nothing. It takes attributes on its `<input>`, such as `placeholder`, `name`, `disabled`,
`readonly`, `required` and `aria-invalid`. `type` is unset, so it is `text`, as upstream's is.

### The `asInput` modifier

`{{asInput name=…}}` makes an `<input>` of your own look like Joinery's, for example one that
another library renders. It adds the class and attributes below, and keeps them current.
`inputClasses()` and `inputAttributes(options)` return the same, for code of your own. It leaves the
value to the element. Add [`{{nativeValue}}`](/primitives/native-value.md) for the behaviour of
`@value`.

```gts
import { asInput } from '@ember-joinery/ember'

<template><MaskedInput {{asInput name="phone"}} /></template>
```

### Data attributes

| Attribute           | Value       |
| ------------------- | ----------- |
| `class`             | `jn-input`  |
| `data-slot`         | `input`     |
| `data-test-jn`      | `input`     |
| `data-test-jn-name` | its `@name` |

## Keyboard interactions

| Key    | What it does                          |
| ------ | ------------------------------------- |
| `Tab`  | Moves focus to the input, and past it |
| Typing | Edits its value, as any native input  |

It is a native `<input>`, so the browser handles editing, selection and other behaviour. A disabled
input leaves the tab order.

## Accessibility

- Name it with a `<label for>` (or a [Field](/components/field.md)'s `FieldLabel`), `aria-label` or
  `aria-labelledby`. A placeholder alone is not a good name, because it disappears when someone
  types.
- Mark an error with `aria-invalid="true"`. Point `aria-describedby` at the message. `InputHarness`
  reads both.
- `disabled` takes it out of the tab order and dims it. `readonly` keeps it focusable.

## Testing

`InputHarness` from `@ember-joinery/test-support` drives an `<Input>`, or any `<input>` with
the `asInput` modifier:

```ts
import { InputHarness } from '@ember-joinery/test-support'

const email = new InputHarness('email') // <Input @name="email">
await email.fillIn('ada@example.com')
await email.read('value').should.equal('ada@example.com')
await email.read('label').should.equal('Email')
```

| Member               | What it is                                                                                     |
| -------------------- | ---------------------------------------------------------------------------------------------- |
| `control`            | The `<input>`                                                                                  |
| `value`              | What it holds now                                                                              |
| `type`               | Its `type`: `text`, `email`, `file`…                                                           |
| `placeholder`        | Its `placeholder`                                                                              |
| `label`              | Its accessible name: `aria-labelledby`'s text, `aria-label`, its label, `title` or placeholder |
| `description`        | The text its `aria-describedby` names                                                          |
| `isDisabled`         | Whether it is `disabled`                                                                       |
| `isReadOnly`         | Whether it is `readonly`                                                                       |
| `isRequired`         | Whether it is `required`                                                                       |
| `isInvalid`          | `aria-invalid`, other than `false` or empty                                                    |
| `isFocused`          | Whether it has focus                                                                           |
| `fileNames`          | For a file input, the names of the files chosen                                                |
| `fillIn(text)`       | Replaces what it holds, as pasting does                                                        |
| `typeIn(text)`       | Types after what it holds, one key at a time                                                   |
| `clear()`            | Empties it                                                                                     |
| `chooseFiles(files)` | For a file input, chooses files, as the file picker does                                       |
| `focus()`, `blur()`  | Moves focus to it, or away                                                                     |

## Upstream

shadcn/ui's [Input](https://ui.shadcn.com/docs/components/radix/input), from
`apps/v4/registry/bases/radix/ui/input.tsx` at shadcn-ui/ui@8ab2771, in the Nova style.
