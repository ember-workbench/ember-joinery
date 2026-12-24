# Label

Renders an accessible label for controls.

<Example @name="label-demo" @title="Label" />

For form fields, use the [Field](/components/field.md) component, which includes a built-in
label, description and error handling.

## Installation

```bash
pnpm add @ember-joinery/ember
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add label
```

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { Label } from '@ember-joinery/ember'
```

## Usage

```gts
<Label for="email">Your email address</Label>
```

It renders a native `<label>`. Tie it to its control with `for` (React's `htmlFor`), or put the
control inside it. A click on the label then focuses or toggles the control.

## Label in Field

For form fields, use the [Field](/components/field.md) component, which includes built-in
`FieldLabel`, `FieldDescription` and `FieldError` components.

<Example @name="field-demo" @title="Label in Field" />

## Disabled

The label dims when its control is disabled. To get this, mark the control with the `peer` class,
and put it immediately before the label (`peer-disabled:opacity-50`). Or give an ancestor with the
`group` class the attribute `data-disabled="true"` (`group-data-[disabled=true]:opacity-50`). This
example is Joinery's own. Its second label does the same as the first, beside a native checkbox.

<Example @name="label-native" @title="Disabled" />

## RTL

Inside an element with `dir="rtl"`, the label and its control lay out from right to left (see
[Direction](/primitives/direction.md)).

<Example @name="label-rtl" @title="RTL" @dir="rtl" />

## API Reference

### Label

| Argument | Type     | Default | What it does                                       |
| -------- | -------- | ------- | -------------------------------------------------- |
| `@as`    | tag name | `label` | The tag to render                                  |
| `@name`  | `string` |         | Its name, for `LabelHarness` (`data-test-jn-name`) |

It yields its block and takes attributes, `for` among them. It is the primitives'
[`Label`](/primitives/label.md) with Joinery's styles. A double click on its text does not select
the text.

### The `asLabel` modifier

`{{asLabel name=…}}` makes any element or component a label, as upstream's `asChild` does. It adds
the class, the attributes below and the double-click behaviour. On anything but a `<label>`, name
the control with `aria-labelledby` instead of `for`. `labelClasses()` and `labelAttributes(options)`
return the class and attributes, for code of your own.

### Data attributes

| Attribute           | Value       |
| ------------------- | ----------- |
| `class`             | `jn-label`  |
| `data-slot`         | `label`     |
| `data-test-jn`      | `label`     |
| `data-test-jn-name` | its `@name` |

## Keyboard interactions

A label takes no focus. Its control does, and the browser moves focus to the control when the user
clicks the label.

## Accessibility

- When `for` ties a `<label>` to its control (or the label wraps it), the label names the control.
  The label is then also a larger target for the pointer.
- One label names one control. For a group of controls, use a `<fieldset>` and `<legend>`, or
  [Field](/components/field.md)'s `FieldSet`.
- The label dims with a disabled control. Assistive technology reads the control's own `disabled`.

## Testing

`LabelHarness` from `@ember-joinery/test-support` finds a label (`data-test-jn="label"`):

```ts
import { LabelHarness } from '@ember-joinery/test-support'

const email = new LabelHarness('email') // <Label @name="email">
await email.read('text').should.equal('Your email address')
await email.click() // focuses the input it names
```

| Member              | What it is                                                              |
| ------------------- | ----------------------------------------------------------------------- |
| `text`              | The text it shows                                                       |
| `control`           | The control it labels (its `for` element, or the one inside), or `null` |
| `isControlDisabled` | Whether that control is disabled                                        |
| `click()`           | Clicks it, which the browser passes to the control                      |

## Upstream

shadcn/ui's [Label](https://ui.shadcn.com/docs/components/radix/label), from
`apps/v4/registry/bases/radix/ui/label.tsx` at shadcn-ui/ui@8ab2771, in the Nova style, on
Radix's `Label`.
