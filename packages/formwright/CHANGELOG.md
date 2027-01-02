# @ember-joinery/formwright

## 2.6.1

### Patch Changes

- Updated dependencies [4173e31]
  - @ember-joinery/ember@2.6.1
  - @ember-joinery/primitives@2.6.1
  - @ember-joinery/test-support@2.6.1

## 2.6.0

### Patch Changes

- Updated dependencies [5cde341]
  - @ember-joinery/ember@2.6.0
  - @ember-joinery/test-support@2.6.0
  - @ember-joinery/primitives@2.6.0

## 2.5.0

### Patch Changes

- 3c231fc: A `number` field keeps what the user types while it says the same number, so `1.05` can be typed: `1.0` does not become `1`. A `date-picker` field shows an invalid `Date` as no date, and does not stop the render.
- Updated dependencies [e639a7a]
- Updated dependencies [fd47ec7]
- Updated dependencies [e639a7a]
- Updated dependencies [e639a7a]
- Updated dependencies [c9fcee8]
- Updated dependencies [499874c]
- Updated dependencies [e639a7a]
- Updated dependencies [499874c]
- Updated dependencies [fd47ec7]
- Updated dependencies [5ca0417]
  - @ember-joinery/primitives@2.5.0
  - @ember-joinery/ember@2.5.0
  - @ember-joinery/test-support@2.5.0

## 2.4.0

### Patch Changes

- Updated dependencies [fd770a5]
- Updated dependencies [fd770a5]
  - @ember-joinery/ember@2.4.0
  - @ember-joinery/primitives@2.4.0
  - @ember-joinery/test-support@2.4.0

## 2.3.0

### Minor Changes

- 89e582f: New: Joinery's CSS sets out Formwright's `f.List` (`@ember-formwright/ember` 4.2 and later) in
  shadcn's look. The list is a FieldSet, and its legend is a FieldLegend, in each style. Each item
  is a row of Fields. Its buttons come after the Fields, in line with the controls, also when a
  Field shows an error. In a list narrower than 24rem, the Fields stack and the buttons go under
  them. Put `{{asButton}}` on the buttons to make them Joinery Buttons. Without it, they look like
  the outline Button of the style. The tests and the guide use Formwright 4.2.

### Patch Changes

- Updated dependencies [89e582f]
- Updated dependencies [72655c4]
  - @ember-joinery/ember@2.3.0
  - @ember-joinery/primitives@2.3.0
  - @ember-joinery/test-support@2.3.0

## 2.2.0

### Patch Changes

- Updated dependencies [e5e925a]
- Updated dependencies [9d7f1d9]
  - @ember-joinery/primitives@2.2.0
  - @ember-joinery/ember@2.2.0
  - @ember-joinery/test-support@2.2.0

## 2.1.0

### Patch Changes

- Updated dependencies [bd67b62]
- Updated dependencies [bd67b62]
- Updated dependencies [bd67b62]
- Updated dependencies [f59c90e]
- Updated dependencies [bd67b62]
- Updated dependencies [bd67b62]
- Updated dependencies [bd67b62]
  - @ember-joinery/ember@2.1.0
  - @ember-joinery/primitives@2.1.0
  - @ember-joinery/test-support@2.1.0

## 2.0.0

### Major Changes

- 23d3bca: `@ember-joinery/formwright` uses Formwright 4: its peers `@ember-formwright/ember` and
  `@ember-formwright/test-support` are `^4.0.0` (before, `^1.3.0`). Formwright 1 is not supported
  any more, because Formwright 2 changed the types of a control. The gate ran with Formwright 4.0.1.

  - The package declares each control name of `registerJoineryControls()` for Glint, in
    Formwright's `FormwrightControls` and `FormwrightChoiceControls`. Glint then checks a field
    against Joinery's component of that name. For example, `<field.Control @rows={{6}} />` on a
    `textarea` field is correct.
  - A path must hold what its control stores, as Formwright 2 says. Type the path of a `number`,
    `currency`, `select`, `native-select`, `combobox`, `rating`, `date-picker`, or single
    `toggle-group` field to hold `null` (`seats: number | null`).
  - Each control takes its own arguments as Formwright 2 types them (`OptionArgs`, `RangeArgs`,
    `LengthArgs`, `CurrencyArgs`). The `date-picker` control declares `@locale`. The `currency`
    control no longer passes `@min`, `@max` and `@step` to Formwright's currency control, which
    never read them.
  - `isOptionDisabled(key)` of the choice field harnesses (`CheckboxGroupFieldHarness` and the
    others) is async, as Formwright's `FieldHarness.isOptionDisabled` is now:
    `await form.tasks.isOptionDisabled('push')`.

  A major change of one Joinery package is a major change of all of them, because the packages
  version together.

### Minor Changes

- 50c23df: The `radio`, `checkbox-group`, `combobox` and `native-select` controls take a block for the
  content of each option, as the `select` and `toggle-group` controls do. A radio group or a
  checkbox group gives the block `option.Title` and `option.Description`, then the option:
  `<field.Control @variant="card" as |option plan|><option.Title>{{plan.name}}</option.Title>`.
  A combobox gives the block the option, for each item. A native select gives it the option, for
  the text of each `<option>`. `@options` stays the data. Without a block, the accessors write
  each option as before.

  The harnesses read both forms: `optionLabel(key)` and `optionDescription(key)` on
  `RadioGroupFieldHarness` and `CheckboxGroupFieldHarness`, `itemTexts` on
  `ComboboxFieldHarness`, and `text` and `optionText(key)` on `NativeSelectFieldHarness`.

### Patch Changes

- 26f54c4: The homepage and the docs links are now on https://ember-workbench.dev/.
- Updated dependencies [23d3bca]
- Updated dependencies [23d3bca]
- Updated dependencies [50c23df]
- Updated dependencies [26f54c4]
- Updated dependencies [50c23df]
- Updated dependencies [23d3bca]
- Updated dependencies [48e66e2]
- Updated dependencies [50c23df]
- Updated dependencies [50c23df]
- Updated dependencies [50c23df]
- Updated dependencies [23d3bca]
  - @ember-joinery/ember@2.0.0
  - @ember-joinery/primitives@2.0.0
  - @ember-joinery/test-support@2.0.0

## 1.1.0

### Patch Changes

- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
  - @ember-joinery/ember@1.1.0
  - @ember-joinery/test-support@1.1.0
  - @ember-joinery/primitives@1.1.0

## 1.0.1

### Patch Changes

- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
  - @ember-joinery/primitives@1.0.1
  - @ember-joinery/ember@1.0.1
  - @ember-joinery/test-support@1.0.1

## 1.0.0

### Major Changes

- a73065d: `@ember-joinery/formwright` is a new opt-in package that builds Joinery's forms on Formwright, as
  shadcn's are built on react-hook-form. `setupJoineryForms()` registers Joinery's inputs as
  Formwright controls (`input` and its types, `number`, `currency`, `textarea`, `select`,
  `native-select`, `combobox`, `checkbox`, `checkbox-group`, `radio`, `switch`, `toggle`,
  `toggle-group`, `slider`, `range`, `rating`, `input-otp` and `date-picker`), so Formwright's own
  names render Joinery's components, and makes `JoineryFieldLayout` the layout every field uses:
  shadcn's Field around a FieldLabel, the control, a FieldDescription and a FieldError, or a FieldSet
  under a FieldLegend for a group control, in each control's orientation, or
  `@layout="joinery-vertical"`, `joinery-horizontal` or `joinery-responsive`.
  `registerJoineryControls({ only, except })` and `registerJoineryLayouts()` register them alone, each
  control is exported for `@control={{…}}`, and `asFieldErrors` makes a layout of your own's errors a
  FieldError. A textarea field's `@showCount` shows its count in an Input Group addon, as Formwright's
  own textarea shows one. Its `/test-support` has a field harness for each control on Formwright's
  `FieldHarness` (`InputFieldHarness`, `SelectFieldHarness`, `RadioGroupFieldHarness`,
  `DatePickerFieldHarness`…), each reaching Joinery's own harness for its component, and `@form` and
  `findForm()`, which find a Formwright form inside a Joinery harness, following its portalled and
  top-layer parts, so a form in a dialog is the dialog's. `@ember-joinery/ember`'s `joinery.css` now
  styles Formwright's fields (`formwright.css`): it takes Formwright's wrappers out of the Field's box
  tree and restates the Field's rules one wrapper down. Nothing in the core packages imports it.

### Minor Changes

- 17c5b5c: The Formwright controls' built-in strings go through the app's translator, from
  `@ember-joinery/formwright/messages`: the date picker's placeholder, the combobox's empty text,
  and a range slider's thumb names (`{label}, {thumb}`, with the slider's own `Minimum` and
  `Maximum`); a rating's stars use the primitives' message. An argument still wins. The date
  picker's and the currency control's `@locale` default to the translator's.

### Patch Changes

- a53c07b: Type checks in package source use `@sindresorhus/is` (`isString`, `isFunction`, …) instead of `typeof`, and a lint rule keeps it that way. `@sindresorhus/is` is a new runtime dependency, so `ember-joinery add` now installs it into the app for most components, `icon` included. `isNumber` rejects `NaN`, so a `NaN` reaching a numeric check now takes the non-number branch.
- a73065d: Every package's tarball carries Joinery's `LICENSE.md` and `NOTICE`, with the licences and
  notices of what it ports (shadcn/ui, ember-primitives, sonner, recharts and the rest), copied in
  from the repository's root by the package's `prepack`.
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [17c5b5c]
- Updated dependencies [17c5b5c]
- Updated dependencies [99eab0c]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
  - @ember-joinery/primitives@1.0.0
  - @ember-joinery/ember@1.0.0
  - @ember-joinery/test-support@1.0.0
