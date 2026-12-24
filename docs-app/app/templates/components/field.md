# Field

Combine labels, controls, and help text to compose accessible form fields and grouped inputs.

<Example @name="field-demo" @title="Field" />

## Installation

```bash
pnpm add @ember-joinery/ember lucide
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add field
```

It also copies the components that it uses: Label and Separator.

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the parts where you use them:

```gts
import {
  Field,
  FieldContent,
  FieldDescription,
  FieldError,
  FieldGroup,
  FieldLabel,
  FieldLegend,
  FieldSeparator,
  FieldSet,
  FieldTitle,
} from '@ember-joinery/ember'
```

## Usage

```gts
<FieldSet>
  <FieldLegend>Profile</FieldLegend>
  <FieldDescription>This appears on invoices and emails.</FieldDescription>
  <FieldGroup>
    <Field>
      <FieldLabel for="name">Full name</FieldLabel>
      <Input id="name" autocomplete="off" placeholder="Evil Rabbit" />
      <FieldDescription>This appears on invoices and emails.</FieldDescription>
    </Field>
    <Field @invalid={{true}}>
      <FieldLabel for="username">Username</FieldLabel>
      <Input id="username" autocomplete="off" aria-invalid="true" />
      <FieldError>Choose another username.</FieldError>
    </Field>
    <Field @orientation="horizontal">
      <Switch id="newsletter" />
      <FieldLabel for="newsletter">Subscribe to the newsletter</FieldLabel>
    </Field>
  </FieldGroup>
</FieldSet>
```

Each part is a component of its own, as upstream's are, so they nest in any order. Tie a
`FieldLabel` to its control with `for` (React's `htmlFor`).

## Composition

### Field

A single control with label, helper text, and validation.

```text
Field
├── FieldLabel
├── Input / Textarea / Switch / Select
├── FieldDescription
└── FieldError
```

### FieldGroup

Related fields in one group. Use `FieldSeparator` between sections when needed.

```text
FieldGroup
├── Field
│   ├── FieldLabel
│   ├── Input / Textarea / Switch / Select
│   ├── FieldDescription
│   └── FieldError
├── FieldSeparator
└── Field
    ├── FieldLabel
    └── Input / Textarea / Switch / Select
```

### FieldSet

A semantic group with a legend and a description. It usually contains a `FieldGroup`.

```text
FieldSet
├── FieldLegend
├── FieldDescription
└── FieldGroup
    ├── Field
    │   ├── FieldLabel
    │   ├── Input / Textarea / Switch / Select
    │   ├── FieldDescription
    │   └── FieldError
    └── Field
        ├── FieldLabel
        └── Input / Textarea / Switch / Select
```

## Anatomy

You use the `Field` family to compose accessible forms. A typical field has this structure:

```gts
<Field>
  <FieldLabel for="input-id">Label</FieldLabel>
  {{! Input, Select, Switch, etc. }}
  <FieldDescription>Optional helper text.</FieldDescription>
  <FieldError>Validation message.</FieldError>
</Field>
```

- `Field` is the core wrapper for a single field.
- `FieldContent` is a flex column that groups the label and the description. If you have no
  description, you do not need it.
- Wrap related fields with `FieldGroup`. For a semantic group, use `FieldSet` with `FieldLegend`.

## Form

Upstream builds forms with `Field` and React Hook Form, TanStack Form or Formisch. Joinery's forms
come from [Formwright](/formwright/index.md). Formwright's Field layout uses this anatomy, and it
comes with the Formwright bridge. For a form of plain native controls, the primitives'
[Native Form](/primitives/native-form.md) gives you its `FormData` as an object.

## Input

<Example @name="field-input" @title="Input" />

## Textarea

<Example @name="field-textarea" @title="Textarea" />

## Select

<Example @name="field-select" @title="Select" />

Upstream's `FieldLabel` names nothing. The example's label names the trigger (`for` and the
trigger's `id`), because a combobox must have a name. A [Select](/components/select.md)'s root is an
element with `display: contents`. Radix's root renders no element. So the field's rules for its
direct children reach the trigger through the root. These rules stretch the trigger, as upstream's
rules do.

## Slider

<Example @name="field-slider" @title="Slider" />

A `FieldTitle` gives the field its title, because a `<label>` cannot label a slider's thumbs. The
description shows the two values. The [Slider](/components/slider.md) has `role="group"` and
`aria-label`, so it has a name as a group. Upstream's `aria-label` is on a root with no role, so it
names nothing.

## Fieldset

<Example @name="field-fieldset" @title="Fieldset" />

## Checkbox

<Example @name="field-checkbox" @title="Checkbox" />

## Radio

<Example @name="field-radio" @title="Radio" />

## Switch

<Example @name="field-switch" @title="Switch" />

## Choice Card

Wrap `Field` components inside `FieldLabel` to create selectable field groups. This works with
`RadioGroup`'s items, `Checkbox` and `Switch` components.

<Example @name="field-choice-card" @title="Choice Card" />

## Field Group

Stack `Field` components with `FieldGroup`. Add `FieldSeparator` to divide them.

<Example @name="field-group" @title="Field Group" />

## RTL

Inside an element with `dir="rtl"`, every part lays out from right to left (see
[Direction](/primitives/direction.md)).

<Example @name="field-rtl" @title="RTL" @dir="rtl" />

## Responsive Layout

- **Vertical fields:** The default orientation stacks label, control, and helper text. It is ideal
  for mobile-first layouts.
- **Horizontal fields:** Set `@orientation="horizontal"` on `Field` to align the label and
  control side-by-side. Pair with `FieldContent` to keep descriptions aligned.
- **Responsive fields:** Set `@orientation="responsive"` for automatic column layouts inside
  container-aware parents. `FieldGroup` is the container (`@container/field-group`). A responsive
  field lays out side by side when its group is at least 28rem wide.

<Example @name="field-responsive" @title="Responsive Layout" />

## Validation and Errors

- Give `Field` `@invalid={{true}}` to put the whole block in an error state. This is upstream's
  `data-invalid`, and `data-invalid="true"` also works.
- Add `aria-invalid="true"` on the control itself for assistive technologies.
- Render `FieldError` immediately after the control or inside `FieldContent` to keep error
  messages aligned with the field.

```gts
<Field @invalid={{true}}>
  <FieldLabel for="email">Email</FieldLabel>
  <Input id="email" type="email" aria-invalid="true" />
  <FieldError>Enter a valid email address.</FieldError>
</Field>
```

## API Reference

### FieldSet

Container that renders a semantic `fieldset` with spacing presets.

| Argument | Type     | Default    | What it does                                          |
| -------- | -------- | ---------- | ----------------------------------------------------- |
| `@as`    | tag name | `fieldset` | The tag to render                                     |
| `@name`  | `string` |            | Its name, for `FieldSetHarness` (`data-test-jn-name`) |

```gts
<FieldSet>
  <FieldLegend>Delivery</FieldLegend>
  <FieldGroup>{{! Fields }}</FieldGroup>
</FieldSet>
```

Give it `disabled` to disable every control in it, as with any `<fieldset>`.

### FieldLegend

Legend element for a `FieldSet`. Switch to the `label` variant to align with label sizing.

| Argument   | Type                  | Default  | What it does      |
| ---------- | --------------------- | -------- | ----------------- |
| `@variant` | `"legend" \| "label"` | `legend` | How it is set     |
| `@as`      | tag name              | `legend` | The tag to render |

```gts
<FieldLegend @variant="label">Notification Preferences</FieldLegend>
```

The `label` variant applies label sizing and alignment. It is useful if you have nested `FieldSet`s.

### FieldGroup

Layout wrapper that stacks `Field` components and enables container queries for responsive
orientations.

| Argument | Type     | Default | What it does                                            |
| -------- | -------- | ------- | ------------------------------------------------------- |
| `@as`    | tag name | `div`   | The tag to render                                       |
| `@name`  | `string` |         | Its name, for `FieldGroupHarness` (`data-test-jn-name`) |

For a list of checkboxes, give it `data-slot="checkbox-group"`, as upstream's examples do. This puts
the checkboxes closer together.

### Field

The core wrapper for a single field. It provides orientation control, invalid state styling, and
spacing.

| Argument       | Type                                         | Default    | What it does                                          |
| -------------- | -------------------------------------------- | ---------- | ----------------------------------------------------- |
| `@orientation` | `"vertical" \| "horizontal" \| "responsive"` | `vertical` | How it lays out its label, control and text           |
| `@invalid`     | `boolean`                                    | `false`    | Its error state (`data-invalid="true"`)               |
| `@disabled`    | `boolean`                                    | `false`    | Dims its labels (`data-disabled="true"`); styles only |
| `@as`          | tag name                                     | `div`      | The tag to render                                     |
| `@name`        | `string`                                     |            | Its name, for `FieldHarness` (`data-test-jn-name`)    |

```gts
<Field @orientation="horizontal">
  <FieldLabel for="remember">Remember me</FieldLabel>
  <Switch id="remember" />
</Field>
```

`@disabled` only styles the field. Disable its control too.

### FieldContent

Flex column that groups control and descriptions when the label is beside the control. If you have
no description, you do not need it.

```gts
<Field>
  <Checkbox id="notifications" />
  <FieldContent>
    <FieldLabel for="notifications">Notifications</FieldLabel>
    <FieldDescription>Email, SMS, and push options.</FieldDescription>
  </FieldContent>
</Field>
```

### FieldLabel

Label styled for both direct inputs and nested `Field` children. It is a
[Label](/components/label.md), so it takes Label's arguments (`@as`, `@name`, for its
`LabelHarness`).

```gts
<FieldLabel for="email">Email</FieldLabel>
```

### FieldTitle

Renders a title with label styling inside `FieldContent`.

```gts
<FieldContent>
  <FieldTitle>Enable Touch ID</FieldTitle>
  <FieldDescription>Unlock your device faster.</FieldDescription>
</FieldContent>
```

### FieldDescription

Helper text slot that automatically balances long lines in horizontal layouts.

```gts
<FieldDescription>We never share your email with anyone.</FieldDescription>
```

### FieldSeparator

Visual divider to separate sections inside a `FieldGroup`. It can contain inline content.

```gts
<FieldSeparator>Or continue with</FieldSeparator>
```

### FieldError

Accessible error container that accepts a block or an `@errors` array.

| Argument  | Type                                       | Default | What it does                       |
| --------- | ------------------------------------------ | ------- | ---------------------------------- |
| `@errors` | `Array<{ message?: string } \| undefined>` |         | The errors, when there is no block |
| `@as`     | tag name                                   | `div`   | The tag to render                  |

```gts
<FieldError @errors={{this.errors.username}} />
```

When the `@errors` array contains two or more messages, the component renders a list. A message that
repeats shows once. With no block and no messages, it renders nothing. The issues of any validator
work, if each has a `message`. This includes the issues of a
[Standard Schema](https://standardschema.dev/) library (Zod, Valibot, ArkType). Pass the `issues`
array from the schema result.

### Modifiers

Each part with nothing of its own to render has a modifier. The modifier gives an element or
component of your own the part's classes and attributes. The modifiers are `asField` (with
`orientation`, `invalid`, `disabled` and `name`), `asFieldSet`, `asFieldLegend` (`variant`),
`asFieldGroup`, `asFieldContent`, `asFieldLabel`, `asFieldTitle` and `asFieldDescription`.

```gts
<section {{asField orientation="horizontal"}}>…</section>
```

### Data attributes

| Part        | Attribute           | Value                                                        |
| ----------- | ------------------- | ------------------------------------------------------------ |
| field set   | `class`             | `jn-field-set`                                               |
| field set   | `data-slot`         | `field-set`                                                  |
| field set   | `data-test-jn`      | `field-set`                                                  |
| legend      | `class`             | `jn-field-legend`                                            |
| legend      | `data-slot`         | `field-legend`                                               |
| legend      | `data-variant`      | `legend` or `label`                                          |
| legend      | `data-test-jn-part` | `legend`                                                     |
| field group | `class`             | `jn-field-group group/field-group`                           |
| field group | `data-slot`         | `field-group`                                                |
| field group | `data-test-jn`      | `field-group`                                                |
| field       | `role`              | `group`                                                      |
| field       | `class`             | `jn-field group/field jn-field-orientation-<orientation>`    |
| field       | `data-slot`         | `field`                                                      |
| field       | `data-orientation`  | its `@orientation`                                           |
| field       | `data-invalid`      | `true` while `@invalid`                                      |
| field       | `data-disabled`     | `true` while `@disabled`                                     |
| field       | `data-test-jn`      | `field`                                                      |
| content     | `class`             | `jn-field-content group/field-content`                       |
| content     | `data-slot`         | `field-content`                                              |
| content     | `data-test-jn-part` | `content`                                                    |
| label       | `class`             | `jn-label jn-field-label group/field-label peer/field-label` |
| label       | `data-slot`         | `field-label`                                                |
| label       | `data-test-jn`      | `label`                                                      |
| title       | `class`             | `jn-field-title`                                             |
| title       | `data-slot`         | `field-label`, as upstream's                                 |
| title       | `data-test-jn-part` | `title`                                                      |
| description | `class`             | `jn-field-description`                                       |
| description | `data-slot`         | `field-description`                                          |
| description | `data-test-jn-part` | `description`                                                |
| separator   | `class`             | `jn-field-separator`                                         |
| separator   | `data-slot`         | `field-separator`                                            |
| separator   | `data-content`      | `true` when it has a block, else `false`                     |
| separator   | `data-test-jn-part` | `separator`                                                  |
| error       | `role`              | `alert`                                                      |
| error       | `class`             | `jn-field-error`                                             |
| error       | `data-slot`         | `field-error`                                                |
| error       | `data-test-jn-part` | `error`                                                      |

A separator's line is a decorative [Separator](/components/separator.md) with the class
`jn-field-separator-line`, and its text a `<span class="jn-field-separator-content"
data-slot="field-separator-content">`. A list of errors is a `<ul class="jn-field-error-list">`.

## Keyboard interactions

Field adds no keys of its own. Tab moves through its controls, and each control keeps its own
keyboard pattern. A press on a `FieldLabel` focuses or toggles the control that it is `for`. A press
anywhere on a choice card chooses that card.

## Accessibility

- `FieldSet` and `FieldLegend` keep related controls grouped for keyboard and assistive tech
  users.
- `Field` outputs `role="group"` so nested controls inherit labeling from `FieldLabel` and
  `FieldLegend` when combined.
- Use only a few `FieldSeparator`s, so that screen readers find clear section boundaries.
- `FieldError` has `role="alert"`, so a screen reader announces an error when it appears.
- In a choice card, the control's label holds the whole field. Browsers name the control from that
  label. But axe cannot see a name through the field's `role="group"`. So Joinery's choice-card
  examples also give each control `aria-labelledby`, which points to its card's `FieldTitle`.

## Testing

`FieldHarness`, `FieldSetHarness` and `FieldGroupHarness` from `@ember-joinery/test-support` read a
field, a field set and a field group. To find the control inside, use `find()`:

```ts
import { FieldHarness, InputHarness } from '@ember-joinery/test-support'

const email = new FieldHarness('email') // <Field @name="email">
await email.read('label').should.equal('Email')
await email.read('error').should.equal('Enter a valid email address.')
await email.read('isInvalid').should.be.true()
await email.find(InputHarness).fillIn('ada@example.com')
```

A `FieldLabel` is a Label, so `LabelHarness` drives it.

### FieldHarness

| Member         | What it is                                                                                   |
| -------------- | -------------------------------------------------------------------------------------------- |
| `label`        | Its label's text: its `FieldLabel`, `FieldTitle` or `<label>`, or the `FieldLabel` around it |
| `labelElement` | That label's element, or `null`                                                              |
| `control`      | The control its `FieldLabel` labels, or `null`                                               |
| `description`  | Its descriptions' text, joined                                                               |
| `descriptions` | Each description's text                                                                      |
| `error`        | The error it shows, or `''`                                                                  |
| `errors`       | Each error it shows (one, or each item of a list)                                            |
| `errorElement` | Its `FieldError`, while one shows, or `null`                                                 |
| `isInvalid`    | `data-invalid="true"`                                                                        |
| `isDisabled`   | `data-disabled="true"`                                                                       |
| `orientation`  | `vertical`, `horizontal` or `responsive`                                                     |
| `content`      | Its `FieldContent`, or `null`                                                                |
| `title`        | Its `FieldTitle`'s text, or `''`                                                             |
| `text`         | All the text it shows                                                                        |

### FieldSetHarness

| Member          | What it is                                                 |
| --------------- | ---------------------------------------------------------- |
| `legend`        | Its legend's text, or `''`                                 |
| `legendVariant` | `legend` or `label`, or `null` without a legend            |
| `description`   | Its own descriptions' text, joined (not its fields')       |
| `fields`        | A `FieldHarness` for each field in it                      |
| `isDisabled`    | Whether it is disabled, which disables every control in it |
| `text`          | All the text it shows                                      |

### FieldGroupHarness

| Member       | What it is                                   |
| ------------ | -------------------------------------------- |
| `fields`     | A `FieldHarness` for each field in it        |
| `fieldSets`  | A `FieldSetHarness` for each field set in it |
| `separators` | Each separator's text, `''` for a plain line |

## Upstream

shadcn/ui's [Field](https://ui.shadcn.com/docs/components/radix/field), from
`apps/v4/registry/bases/radix/ui/field.tsx` at shadcn-ui/ui@8ab2771, in the Nova style. Two
line heights differ from upstream's:

- A `FieldTitle` is 19.25px tall, where upstream's is 20px (in Nova, Luma, Maia, Rhea, Vega and
  Sera). Upstream's `cn()` drops the title rule's `leading-*` class for the `text-*` class after it.
  Joinery's ported style sheets keep a rule's classes as they are written.
- Sera's field labels are `leading-snug`, where upstream's are `leading-relaxed`. A field label is
  also a Label. Joinery's style sheets put the label's line height after the field label's. So
  Joinery restores the field label's line height, which is `leading-snug` in the other seven styles.
