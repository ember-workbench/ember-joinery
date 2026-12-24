# Masked Input

A text input that shapes its text as the user types. Use it for a phone number, a postal code, a
price, a date or a time.

<div class="callout">

**An opt-in add-on.** Masked Input is in its own package, `@ember-joinery/maskito`, built on
[Maskito](https://maskito.dev). Nothing in Joinery's core packages imports it, so an app that does
not install it does not load Maskito.

</div>

shadcn/ui has no masked input, so this one is shadcn's [Input](/components/input.md) with a mask on
it. It renders the same `<input>`, with the same classes. It follows the style, base colour and
radius that you pick, as Input does. Its sibling in the same package is
[Phone Input](/components/phone-input.md).

<Example @name="masked-input-demo" @title="Masked Input" />

## Installation

Masked Input is an add-on, so it comes in its own package. Its dependencies are Maskito's packages
(`@maskito/core`, `@maskito/kit` and `@maskito/phone`), and `libphonenumber-js` for phone numbers.
So you do not install them yourself:

```bash
pnpm add @ember-joinery/maskito @ember-joinery/ember
```

`npx ember-joinery add` cannot copy the source of an add-on package yet
([Copy components](/getting-started/copy.md)). Install the package.

It ships no CSS of its own. Joinery's `joinery.css` (or any of its styles) styles it, as it styles
every component. Import the CSS once (see [Installation](/getting-started/installation.md)). Then
import the component where you use it:

```gts
import { MaskedInput, numberMask } from '@ember-joinery/maskito'
```

Each module is also a subpath of its own (`@ember-joinery/maskito/components/masked-input`,
`/maskito`, `/presets`). These subpaths are for a bundler that does not drop what an app leaves
unused.

## Usage

```gts
const phoneMask = {
  mask: ['(', /\d/, /\d/, /\d/, ')', ' ', /\d/, /\d/, /\d/, '-', /\d/, /\d/, /\d/, /\d/],
}

<template>
  <MaskedInput @mask={{phoneMask}} @value={{this.phone}} @onValueChange={{this.setPhone}} />
</template>
```

`@mask` takes any [Maskito options](https://maskito.dev/core-concepts/overview). It can be a `mask`
of fixed characters and patterns (as above), a regular expression or a preset's options. The mask
shapes what the user types, pastes, drops and autofills. It turns away a character that it does not
take. Its fixed characters (the brackets, the space, the dash) go in as the digits reach them.
Backspace steps over them.

The value is the masked text, `(555) 123-4567`, controlled or not (`@value`, `@defaultValue`
and `@onValueChange`), as [Input](/components/input.md)'s is. A value that you pass shows masked, so
`5551234567` shows as `(555) 123-4567`. `@onValueChange` hears the masked text the next time it
changes. A new `@mask` replaces the mask, and no mask removes it. Build the options once (a
constant, a getter with `@cached`, or a preset helper whose arguments do not change). The same
object keeps the same mask, its undo history and its caret.

## Presets

The package wraps `@maskito/kit`'s generators as presets: functions that you can call in a template
with named arguments. It pairs each preset with a function that reads its text back:

| Preset                  | Masks                                                  | Reads back                                       |
| ----------------------- | ------------------------------------------------------ | ------------------------------------------------ |
| `numberMask(params)`    | A number: separators, decimals, `min`, `max`, a prefix | `parseNumber(text, params)`, `formatNumber(n)`   |
| `dateMask(params)`      | A date: `dd/mm/yyyy`, or `mode`, `separator`, `locale` | `parseDate(text, params)`, `formatDate(date)`    |
| `timeMask(params)`      | A time: `HH:MM`, or `mode` (`HH:MM:SS`, `HH:MM AA`…)   | `parseTime(text, params)` (ms), `formatTime(ms)` |
| `dateTimeMask(params)`  | A date and a time: `dd/mm/yyyy, HH:MM`                 |                                                  |
| `dateRangeMask(params)` | Two dates: `dd/mm/yyyy – dd/mm/yyyy`                   |                                                  |

Each takes the generator's own optional parameters, such as `maximumFractionDigits`,
`thousandSeparator`, `prefix`, `postfix`, `mode`, `min`, `max` and `locale`. Without a mode or a
locale, dates are `dd/mm/yyyy` with slashes. Give the reader the same parameters as the preset, so
it reads the same separators.

```gts
<MaskedInput @mask={{numberMask maximumFractionDigits=2 thousandSeparator="," prefix="$"}} />
<MaskedInput @mask={{dateMask mode="mm/dd/yyyy"}} />
<MaskedInput @mask={{timeMask mode="HH:MM AA"}} />
```

<Example @name="masked-input-presets" @title="Presets" />

## Your own input

The `{{maskito}}` modifier masks an `<input>` or `<textarea>` of your own, such as an Input Group's.
Give it the same options as `@mask`. Every `input` listener on the element reads the masked text,
wherever you add the listener. `maskText(text, options)` shapes text that you set from code, as the
mask would.

```gts
import { maskito, maskText } from '@ember-joinery/maskito'

<input {{g.input}} {{maskito this.cardMask}} {{on "input" this.update}} />
```

<Example @name="masked-input-input-group" @title="In an Input Group" />

## RTL

Masked Input gets its direction from the page, as Input does. Inside an element with `dir="rtl"`, it
runs from right to left (see [Direction](/primitives/direction.md)). Its mask works the same in both
directions. A number, a date or a time keeps its digits in order. If the value must always read left
to right, give the input `dir="ltr"`, as [Phone Input](/components/phone-input.md) does.

<Example @name="masked-input-rtl" @title="RTL" @dir="rtl" />

## API Reference

### MaskedInput

| Argument         | Type                      | Default | What it does                                                  |
| ---------------- | ------------------------- | ------- | ------------------------------------------------------------- |
| `@mask`          | `MaskitoOptions \| null`  |         | The mask: Maskito options, a preset's or your own             |
| `@value`         | `string`                  |         | The masked text, controlled; a value you pass is shown masked |
| `@defaultValue`  | `string`                  |         | The text it starts with, uncontrolled                         |
| `@onValueChange` | `(value: string) => void` |         | Called with the masked text whenever it changes               |
| `@name`          | `string`                  |         | Its name, for `MaskedInputHarness` (`data-test-jn-name`)      |

It renders a native `<input>`. Give it `id`, `name`, `placeholder`, `inputmode`, `disabled`,
`aria-invalid` and listeners as attributes, `class` included.

### The modifier and the helpers

| Export                     | What it is                                                                     |
| -------------------------- | ------------------------------------------------------------------------------ |
| `{{maskito options}}`      | Masks an input or textarea of your own; `null` or `undefined` takes it off     |
| `maskText(text, options)`  | Text as the mask would shape it                                                |
| `numberMask`, `dateMask`…  | The presets above, each returning Maskito options                              |
| `parseNumber`, `parseDate` | Read a preset's text back; `formatNumber`, `formatDate`, `formatTime` write it |
| `MaskitoOptions`           | Maskito's options type                                                         |

### Data attributes

| Attribute           | Value                                 |
| ------------------- | ------------------------------------- |
| `class`             | `jn-input`, Input's                   |
| `data-slot`         | `input`, so the style sheets style it |
| `data-test-jn`      | `masked-input`                        |
| `data-test-jn-name` | `@name`                               |

## Keyboard interactions

A masked input is a text input. It is in the tab order, and every key works as it does in a text
input. The mask decides what a key puts in. A character that it does not take does nothing.
Backspace and Delete step over its fixed characters. Ctrl+Z and Ctrl+Shift+Z (⌘Z and ⇧⌘Z) undo and
redo the masked text.

## Accessibility

- It is a native `<input>`. Name it as you name any input: with a `<FieldLabel for>`, `aria-label`
  or `aria-labelledby`. A refused character gives no message. So say what the mask expects in the
  placeholder or a `FieldDescription` (`aria-describedby`).
- Give it the `inputmode` that its mask needs (`numeric`, `decimal`, `tel`), so a phone shows the
  right keyboard. Give it `autocomplete` where the browser can fill it in (`cc-number`, `bday`).
- Mark an error with `aria-invalid="true"`, as on Input. Its ring then turns destructive.

## Testing

`MaskedInputHarness`, from `@ember-joinery/maskito/test-support`, is an
[`InputHarness`](/components/input.md) (for example `value`, `label`, `description`, `isInvalid` and
`fillIn()`). It also types as a browser does, with the `beforeinput` events that the mask answers:

```ts
import { MaskedInputHarness } from '@ember-joinery/maskito/test-support'

const phone = new MaskedInputHarness('phone')
await phone.typeText('5551234567')
await phone.read('value').should.equal('(555) 123-4567')
await phone.backspace(5)
await phone.read('value').should.equal('(555) 12')
```

| Member                 | What it is                                                              |
| ---------------------- | ----------------------------------------------------------------------- |
| `typeText(text)`       | Types at the end, a character at a time, as a keyboard does             |
| `backspace(n)`         | Presses Backspace at the end, `n` times (default 1)                     |
| `deleteForward(at, n)` | Presses Delete `n` times with the caret at `at` (default 1)             |
| `paste(text)`          | Selects everything and pastes over it                                   |
| `drop(text)`           | Drops text at the end, as a drag and drop does                          |
| `undo()`, `redo()`     | Presses Ctrl+Z and Ctrl+Shift+Z                                         |
| `fillIn(text)`         | Replaces the text at once, as autofill does; the mask shapes the result |
| `value`, `label`…      | `InputHarness`'s                                                        |

## Built on

[Maskito](https://github.com/taiga-family/maskito) 5 (Apache 2.0). Its core, `@maskito/core`, masks
the element. The presets call the number, date and time generators of `@maskito/kit`. Formwright's
`@ember-formwright/maskito` offers the same as its `masked` control. This component is the
standalone version, for use without a form library. The first example on this page ports
Formwright's guide example for it.
