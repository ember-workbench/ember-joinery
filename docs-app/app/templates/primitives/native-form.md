# Native Form

A native `<form>` that gives you its `FormData` as an object, when a field changes and when it
submits. It is ember-primitives' Form, with a new name so that it cannot clash with Formwright's
`<Form>`. There is nothing to wire up on the inputs. Give each a `name`, and its first value.

<Example @name="native-form-demo" @title="Native Form" />

## Usage

```gts
import { NativeForm } from '@ember-joinery/primitives/native-form'

<template>
  <NativeForm @onChange={{this.update}}>
    <label>First Name <input name="firstName" value={{this.data.firstName}} /></label>
    <button type="submit">Save</button>
  </NativeForm>
</template>
```

The form calls `@onChange` with its data, the event type (`input` or `submit`), and the event.
It prevents the default of a submit, the page load. The form is uncontrolled: its controls keep
their own values.

Every value is a string, as in a native form. But it converts some values, as form-data-utils
(which ember-primitives uses) does. A number or range input gives a number, and a date input
gives a `Date`. A checkbox without a `value` gives `true` or `false`, and several checkboxes or
a multiple select give an array. A file input gives a `File` (or `File[]`), and a field with
nothing chosen gives `null`. Joinery's Checkbox, Switch and Radio Group take part through their
hidden inputs.

`dataFromEvent(event)` reads the same object from an event of a form of your own. Its
`currentTarget` must be the `<form>`.

## API

| Argument    | Type                               | Default | What it does                                            |
| ----------- | ---------------------------------- | ------- | ------------------------------------------------------- |
| `@onChange` | `(data, eventType, event) => void` |         | Called on each field's `input`, and on `submit`         |
| `@name`     | `string`                           |         | Its name, for `NativeFormHarness` (`data-test-jn-name`) |

It takes attributes on its `<form>`, which renders `data-test-jn="native-form"`.
`NativeFormData` and `NativeFormEventType` are its types.

## Keyboard interactions

| Key     | What it does                                                          |
| ------- | --------------------------------------------------------------------- |
| `Enter` | In a single-line field, submits the form (`@onChange` hears `submit`) |
| `Tab`   | Moves between its controls, as in any form                            |

Enter submits through the form's first submit button, which does nothing while it is disabled. A
form without a submit button submits on Enter only when it has a single text field. In a
textarea, Enter makes a new line. The browser does all of this, as in any native form.

## Accessibility

It is a native `<form>`, so it is as accessible as the controls that you put in it. Label each
control.

## Testing

`NativeFormHarness` from `@ember-joinery/test-support` fills in its fields by name and
submits it, as a user does:

```ts
import { NativeFormHarness } from '@ember-joinery/test-support'

const profile = new NativeFormHarness()
await profile.fillIn('firstName', 'Ada')
await profile.choose('universe', '616')
await profile.submit() // or, from a field: await profile.pressEnter('firstName')
```

| Member                 | What it is                                                     |
| ---------------------- | -------------------------------------------------------------- |
| `form`                 | The `<form>`                                                   |
| `entries`              | Its data as the browser would submit it                        |
| `controls(name)`       | The controls named `name`                                      |
| `fillIn(name, text)`   | Fills in a text field                                          |
| `choose(name, value)`  | Picks a radio                                                  |
| `toggle(name, value?)` | Clicks a checkbox                                              |
| `select(name, value)`  | Selects in a select                                            |
| `submit()`             | Submits it, checking its constraints first, as a submit button |
| `pressEnter(name)`     | Presses Enter in a field, submitting it as the browser does    |

## Upstream

ember-primitives'
[Form](https://github.com/universal-ember/ember-primitives/blob/9584c783bae34e6f0b628ec09a1e1f3cbdb4107e/ember-primitives/src/components/form.gts)
at universal-ember/ember-primitives@9584c78 (0.64.2). Joinery ports `dataFromEvent` from
form-data-utils' `dataFrom`, except for a named `<button>`, which counts only as a submitter.
