# Phone Input

A phone number input with a country picker. It masks the number by the country's rules as the
user types. It stores the number in E.164 form.

<div class="callout">

**An opt-in add-on.** Phone Input is in its own package, `@ember-joinery/maskito`, built on
[Maskito](https://maskito.dev)'s `@maskito/phone` and
[libphonenumber-js](https://gitlab.com/catamphetamine/libphonenumber-js). Nothing in Joinery's
core packages imports it. An app that does not install it does not load Maskito or
libphonenumber-js.

</div>

shadcn/ui has no phone input, so Joinery builds this one from the nearest shadcn parts. It is an
[Input Group](/components/input-group.md). Its addon is a ghost Input Group Button that opens a
[Select](/components/select.md) of countries. Each country has its flag and calling code. It
follows the style, base colour and radius that you pick, as those parts do. Its sibling in the
same package is [Masked Input](/components/masked-input.md).

<Example @name="phone-input-demo" @title="Phone Input" />

## Installation

Phone Input is an add-on, so it comes in its own package. Its dependencies are `@maskito/core`,
`@maskito/kit`, `@maskito/phone` and `libphonenumber-js`. They need no install of their own:

```bash
pnpm add @ember-joinery/maskito @ember-joinery/ember
```

`npx ember-joinery add` cannot copy the source of an add-on package yet
([Copy components](/getting-started/copy.md)). Install the package.

It ships no CSS of its own. Joinery's `joinery.css` (or any of its styles) styles its parts, as
it does every component. Import that once (see [Installation](/getting-started/installation.md)).
Then import the component where you use it:

```gts
import { PhoneInput } from '@ember-joinery/maskito'
```

It loads libphonenumber-js's `min` metadata (about 80 kB), with every country's numbering rules.
The package's root imports every module, this one too. An app that uses only Masked Input can
import Masked Input from its own subpath, `@ember-joinery/maskito/components/masked-input`. Then
the app never loads the metadata.

## Usage

```gts
<PhoneInput @value={{this.phone}} @onValueChange={{this.setPhone}} />
```

## Typing and storing

The value is the number in [E.164](https://en.wikipedia.org/wiki/E.164) form,
`+12125550123`, whatever the input shows. It is `null` while the input is empty. It works
controlled or uncontrolled (`@value`, `@defaultValue` and `@onValueChange`). The input formats a
number that you pass. While the user types a number, the value holds its digits so far, with the
`+`.

The input shows the international format, `+1 212 555-0123`, with the country's calling code
fixed in front. The calling code goes in when the input takes focus. On blur, it comes out again
if nothing follows it. Backspace stops at the calling code. The input is `type="tel"` with
`autocomplete="tel"` and `inputmode="tel"`. So phones show a dial pad, and browsers can fill in
the user's number.

Phone Input reads a pasted, dropped or autofilled number whole, before the mask sees it. The
browser fills a `tel` field with the full international number. Phone Input reads a number that
starts with `+` or `00` in its own country. The picker switches to that country. So a saved
`+44 7400 123456` stays a number of the United Kingdom, however you set up the input. The mask
shapes any other number, such as a national number, for the country shown.

## Choosing a country

The picker shows the country of the value, else `@defaultCountry`, else the first of
`@countries`, else the United States. When you choose another country, the national number typed
so far moves to its calling code. Then focus goes back to the input, so that you can continue to
type.

A pasted, dropped or autofilled number that starts with `+` (or `00`) switches the picker to that
number's country. A value that you pass from another country also switches it. A typed `+` does
not switch the country. The mask keeps the calling code of the country shown in front, so choose
the country first. The closed picker chooses the country whose name starts with the typed
letters, as any Select does.

The country also works controlled or uncontrolled (`@country`, `@defaultCountry` and
`@onCountryChange`). `Intl.DisplayNames` names the countries in `@locale`'s language (the app's
translator's, else the browser's). The picker lists them by name.

## National format

`@national` shows the number as people dial it inside its country, `(212) 555-0123` or
`07400 123456`. It puts the calling code beside the flag. The value is still E.164.

<Example @name="phone-input-national" @title="National format" />

## A list of your own

`@countries` narrows the picker to the countries that you give, as ISO 3166 codes, in their
order. Without `@defaultCountry` or a value, the picker starts on the first of them. Phone Input
refuses a pasted, dropped or autofilled number from a country that the list leaves out. The input
keeps what it held, and stores no other number. Phone Input also refuses a number whose calling
code no country has.

<Example @name="phone-input-countries" @title="Some countries" />

## Validating

The mask limits a number's length, but it cannot tell a whole number from a partial one.
`isValidPhone(value, country?)` checks a stored number with libphonenumber-js. Use it when the
user saves the form, as the first example does:

```ts
import { isValidPhone } from '@ember-joinery/maskito'

isValidPhone('+12125550123') // true
isValidPhone('+1212') // false
```

It returns `false` for `null` and empty strings. It checks against the `min` metadata, which
checks a number's length for its country. To check the digits too, pass the `max` metadata as
the third argument. `formatPhone(value)` returns a stored number in international format, to
show it outside an input.

## RTL

Inside an element with `dir="rtl"`, Phone Input lays out from right to left (see
[Direction](/primitives/direction.md)). The picker moves to the right, at the field's start. The
number is beside it. A phone number reads left to right in any language, so the input is
`dir="ltr"`. Name the countries with `@locale`, and the picker with `@countryLabel`, in the page's
language. The picker's English default name (the input's label, then `country`) is the only text
that Phone Input adds.

<Example @name="phone-input-rtl" @title="RTL" @dir="rtl" />

## API Reference

### PhoneInput

| Argument           | Type                              | Default            | What it does                                                         |
| ------------------ | --------------------------------- | ------------------ | -------------------------------------------------------------------- |
| `@value`           | `string \| null`                  |                    | The number in E.164 form, or `null`, controlled                      |
| `@defaultValue`    | `string \| null`                  |                    | The number it starts with, uncontrolled                              |
| `@onValueChange`   | `(value: string \| null) => void` |                    | Called with the new number whenever it changes                       |
| `@country`         | `CountryCode`                     |                    | The country, controlled (ISO 3166: `US`, `GB`…)                      |
| `@defaultCountry`  | `CountryCode`                     | see below          | The country it starts with, uncontrolled                             |
| `@onCountryChange` | `(country: CountryCode) => void`  |                    | Called with the new country whenever it changes                      |
| `@countries`       | `CountryCode[]`                   | every country      | The countries the picker offers, in this order                       |
| `@national`        | `boolean`                         | `false`            | Show the national format, with the calling code beside the flag      |
| `@locale`          | `string`                          | the translator's   | The language the countries are named in                              |
| `@countryLabel`    | `string`                          | see below          | The picker's whole accessible name                                   |
| `@icon`            | `IconNode`                        | `chevron-down`     | The picker's chevron                                                 |
| `@metadata`        | `MetadataJson`                    | the `min` metadata | libphonenumber-js metadata (`max`, `mobile`, or your own)            |
| `@disabled`        | `boolean`                         | `false`            | Disables the input and the picker                                    |
| `@formName`        | `string`                          |                    | Puts a hidden input by this name in a form, holding the E.164 number |
| `@name`            | `string`                          |                    | Its name, for `PhoneInputHarness` (`data-test-jn-name`)              |

Its attributes go on the `<input>`: `id` (for a `<FieldLabel for>`), `placeholder`,
`aria-invalid`, `aria-describedby`, `required`. An invalid input rings the whole group.

Without `@defaultCountry`, it starts in the country of its value, else the first of
`@countries`, else `US`. Without `@countryLabel`, the picker takes its name from the input. The
name is the input's label (its `aria-labelledby`, its `<label>`, or its `aria-label`), then
`country`, as in `Phone country`.

### The helpers

| Export                                 | What it is                                                               |
| -------------------------------------- | ------------------------------------------------------------------------ |
| `isValidPhone(value, country?, meta?)` | Whether a stored number is valid                                         |
| `formatPhone(value, meta?)`            | A stored number in international format                                  |
| `countryOfPhone(value, current?)`      | The country of a number, keeping `current` while the calling code fits   |
| `phoneMask(country, { national })`     | The Maskito options for a country, for a `{{maskito}}` input of your own |
| `phoneCountries()`, `callingCode(c)`   | Every country the metadata has, and a country's calling code             |
| `countryFlag(country)`                 | A country's flag emoji                                                   |

### Data attributes

| Part    | Attribute            | Value                                                   |
| ------- | -------------------- | ------------------------------------------------------- |
| root    | `data-test-jn`       | `phone-input` (a wrapper with `display: contents`)      |
| root    | `data-test-jn-value` | the country shown                                       |
| group   | `data-slot`          | `input-group`, Input Group's                            |
| group   | `data-country`       | the country shown                                       |
| input   | `data-slot`          | `input-group-control`                                   |
| input   | `data-test-jn`       | `input`, so `InputHarness` drives it                    |
| picker  | `data-test-jn`       | `select`, named `country`, so `SelectHarness` drives it |
| trigger | `data-slot`          | `button` (a ghost, `xs` Input Group Button)             |
| item    | `data-slot`          | `select-item`; its value is the country's code          |

## Keyboard interactions

| Key                        | What it does                                                             |
| -------------------------- | ------------------------------------------------------------------------ |
| `Tab`                      | Moves from the input to the picker, then on                              |
| `Enter`, `Space`, `↓`, `↑` | On the picker, opens the list of countries                               |
| A letter                   | On the closed picker, chooses the next country whose name starts with it |
| `↓`, `↑`, `Home`, `End`    | In the open list, move between countries; typing finds one by name       |
| `Enter`                    | Chooses the country and sends focus to the input                         |
| `Escape`                   | Closes the list and sends focus back to the picker                       |

The input is a text input. The mask decides what a key puts in. Backspace stops at the calling
code.

## Accessibility

- Name the input as you name any input: with a `<FieldLabel for>` (its `id`), `aria-label` or
  `aria-labelledby`. The picker is a `combobox` that takes its name from the input, as in
  `Phone country`. In a form with several phone inputs (the first example), a screen reader can
  tell the pickers apart. The picker's `aria-labelledby` names the input's label and a hidden
  `country`. If a `<label>` has no `id`, Phone Input gives it one. For an input named by
  `aria-label`, the picker's `aria-label` repeats it. `@countryLabel` replaces that whole name, so
  give each picker its own. The picker holds the country's name for assistive technology, which
  skips its flag.
- Each country in the list is an option named by its name and calling code.
- The input reads left to right in any language (`dir="ltr"`), as phone numbers do.

## Testing

`PhoneInputHarness`, from `@ember-joinery/maskito/test-support`, drives the input as a keyboard
or a paste would, and the picker as a Select:

```ts
import { PhoneInputHarness } from '@ember-joinery/maskito/test-support'

const phone = new PhoneInputHarness('phone')
await phone.selectCountry('GB')
await phone.typeText('7400123456')
await phone.read('value').should.equal('+44 7400 123456')
await phone.paste('+33 6 12 34 56 78')
await phone.read('country').should.equal('FR')
```

| Member                                 | What it is                                                |
| -------------------------------------- | --------------------------------------------------------- |
| `value`                                | What the input shows, masked                              |
| `country`                              | The country shown, as its ISO code                        |
| `countryName`                          | Its name, as the picker reads it                          |
| `flag`                                 | The flag the picker shows                                 |
| `callingCode`                          | The calling code beside the flag (`+1`), with `@national` |
| `label`, `description`, `placeholder`  | The input's                                               |
| `isDisabled`, `isInvalid`, `isFocused` | The input's state                                         |
| `input`                                | The input, as an [`InputHarness`](/components/input.md)   |
| `picker`                               | The picker, as a [`SelectHarness`](/components/select.md) |
| `control`, `group`                     | The `<input>` and the Input Group around it               |
| `countries()`                          | Opens the picker and reads its countries' codes           |
| `selectCountry(c)`                     | Opens the picker and chooses a country                    |
| `typeText(text)`                       | Types at the end, as a keyboard does                      |
| `backspace(n)`                         | Presses Backspace at the end, `n` times                   |
| `paste(text)`                          | Selects everything and pastes over it                     |
| `drop(text)`                           | Drops text at the end, as a drag and drop does            |
| `fillIn(text)`                         | Fills the input at once, as the browser's autofill does   |
| `clear()`, `focus()`, `blur()`         | Empties the input, focuses it, takes focus off it         |

## Built on

Phone Input uses [Maskito](https://github.com/taiga-family/maskito) 5 (Apache 2.0): the strict
phone mask of `@maskito/phone`, one country at a time. `@maskito/kit`'s focus and blur plugins
handle the calling code. Phone Input also uses
[libphonenumber-js](https://gitlab.com/catamphetamine/libphonenumber-js) (MIT). Its metadata
holds each country's rules. It converts what the user types to E.164, and finds a number's
country.

Formwright's `@ember-formwright/maskito/phone` offers the same as its `phone` control, without a
country picker. Phone Input is the standalone component, for use without a form library. The
first example on this page ports Formwright's guide example for it. Formwright's office field is
`@strict={{false}}`, which takes any country's number typed from its `+`. Phone Input has a
country picker, so it has no such mode. So that field's hint says to pick the country or paste
the number instead.
