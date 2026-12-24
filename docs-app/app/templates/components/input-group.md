# Input Group

Add addons, buttons, and helper content to inputs.

<Example @name="input-group-demo" @title="Input Group" />

## Installation

```bash
pnpm add @ember-joinery/ember
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add input-group
```

It also copies the components that it uses: Button, Input and Textarea.

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { InputGroup } from '@ember-joinery/ember'
```

## Usage

```gts
import { Search } from 'lucide'
import { Icon, InputGroup } from '@ember-joinery/ember'

<template>
  <InputGroup as |g|>
    <g.Input placeholder="Search..." />
    <g.Addon>
      <Icon @icon={{Search}} />
    </g.Addon>
  </InputGroup>
</template>
```

## Composition

Use the following composition to build an `InputGroup`:

```text
InputGroup
├── g.Input or g.Textarea
├── g.Addon
├── g.Button
└── g.Text
```

## Align

Use the `@align` argument on `g.Addon` to position the addon relative to the input.

For correct focus management, always put `g.Addon` after `g.Input` or `g.Textarea` in the DOM. Use
the `@align` argument to set the visual position of the addon.

### inline-start

Use `@align="inline-start"` to position the addon at the start of the input. This is the
default.

<Example @name="input-group-inline-start" @title="inline-start" />

### inline-end

Use `@align="inline-end"` to position the addon at the end of the input.

<Example @name="input-group-inline-end" @title="inline-end" />

### block-start

Use `@align="block-start"` to position the addon above the input.

<Example @name="input-group-block-start" @title="block-start" />

### block-end

Use `@align="block-end"` to position the addon below the input.

<Example @name="input-group-block-end" @title="block-end" />

## Icon

<Example @name="input-group-icon" @title="Icon" />

## Text

<Example @name="input-group-text" @title="Text" />

## Button

<Example @name="input-group-button" @title="Button" />

A group button is `g.Button`: ghost and `xs` by default, with `@variant` and `@size` (`xs`,
`sm`, `icon-xs`, `icon-sm`). To open a popover from an addon, give the addon the popover's `trigger`
modifier (`<g.Addon {{popover.trigger}}>`). The second group does this. Upstream's
`PopoverTrigger asChild` does the same. A click on the button inside the addon then opens the
popover.

## Kbd

<Example @name="input-group-kbd" @title="Kbd" />

## Dropdown

<Example @name="input-group-dropdown" @title="Dropdown" />

To open a [Dropdown Menu](/components/dropdown-menu.md) from a group button, give it the menu's
`trigger` modifier (`<g.Button {{m.trigger}}>`). Upstream's `DropdownMenuTrigger asChild` does the
same. Put the `DropdownMenu` around the addon, not inside it. Upstream's menu is there too.

Radix portals the menu's content to the body. Joinery's content stays where the menu is in the DOM,
and shows in the top layer. Inside the addon, the menu would thus inherit the addon's text styles.
Its items would have the addon's medium weight.

Around the addon, the layout is the same. The menu's root is an element with `display: contents`.
`input-group.css` restates the group's rules for an addon inside an overlay's root. They give the
input its narrower padding beside the addon, and the addon its pull on a button.

## Spinner

<Example @name="input-group-spinner" @title="Spinner" />

## Textarea

<Example @name="input-group-textarea" @title="Textarea" />

## Custom Input

Add `{{g.control}}` (or the `data-slot="input-group-control"` attribute) to your custom input
for automatic focus state handling.

This example shows a custom textarea that grows with its text. Upstream's example uses a third-party
library. Joinery's example uses a plain `<textarea>` with `field-sizing-content`.

<Example @name="input-group-custom" @title="Custom Input" />

## RTL

Joinery's styles use logical properties. Inside an element with `dir="rtl"`, an input group lays out
from right to left (see [Direction](/primitives/direction.md)). An `inline-start` addon goes on the
right, and its padding follows.

<Example @name="input-group-rtl" @title="RTL" @dir="rtl" />

## API Reference

### InputGroup

The main component that wraps inputs and addons. It yields its parts, `g`, and takes
attributes on its `role="group"` `<div>`.

| Argument | Type     | Default | What it does                                            |
| -------- | -------- | ------- | ------------------------------------------------------- |
| `@as`    | `string` | `div`   | The tag to render instead                               |
| `@name`  | `string` |         | Its name, for `InputGroupHarness` (`data-test-jn-name`) |

```gts
<InputGroup as |g|>
  <g.Input />
  <g.Addon />
</InputGroup>
```

### g.Addon

Shows icons, text, buttons, or other content beside inputs. A press on it (anywhere but on a button
in it) focuses the group's input, as upstream's does.

For correct focus navigation, put the addon after the input. Set the `@align` argument to position
the addon.

| Argument | Type                                                             | Default          |
| -------- | ---------------------------------------------------------------- | ---------------- |
| `@align` | `"inline-start" \| "inline-end" \| "block-start" \| "block-end"` | `"inline-start"` |
| `@as`    | `string`                                                         | `"div"`          |

```gts
<g.Addon @align="inline-end">
  <Icon @icon={{Search}} />
</g.Addon>
```

**For `g.Input`, use the `inline-start` or `inline-end` alignment. For `g.Textarea`, use the
`block-start` or `block-end` alignment.**

An addon can have several `g.Button`s and icons.

```gts
<g.Addon>
  <g.Button>Button</g.Button>
  <g.Button>Button</g.Button>
</g.Addon>
```

### g.Button

Shows buttons in input groups. It is Joinery's [Button](/components/button.md) at its default size,
with the group's own size classes and `type="button"`. Give another `type` to submit.

| Argument   | Type                                                                          | Default    |
| ---------- | ----------------------------------------------------------------------------- | ---------- |
| `@size`    | `"xs" \| "icon-xs" \| "sm" \| "icon-sm"`                                      | `"xs"`     |
| `@variant` | `"default" \| "destructive" \| "outline" \| "secondary" \| "ghost" \| "link"` | `"ghost"`  |
| `@name`    | `string`                                                                      |            |
| `@as`      | `string`, such as `"a"` for a link (which then has no `type`)                 | `"button"` |

```gts
<g.Button>Button</g.Button>
<g.Button @size="icon-xs" aria-label="Copy">
  <Icon @icon={{Copy}} />
</g.Button>
```

### g.Input

Replacement for `<Input />` in input groups. It is Joinery's [Input](/components/input.md), with the
input group styles already applied. It has the unified `data-slot="input-group-control"` for focus
state handling. It takes Input's arguments (`@value`, `@defaultValue`, `@onValueChange`, `@name`)
and attributes.

```gts
<InputGroup as |g|>
  <g.Input placeholder="Enter text..." />
  <g.Addon>
    <Icon @icon={{Search}} />
  </g.Addon>
</InputGroup>
```

### g.Textarea

Replacement for `<Textarea />` in input groups. It is Joinery's [Textarea](/components/textarea.md),
with the textarea group styles already applied. It has the unified `data-slot="input-group-control"`
for focus state handling. It takes Textarea's arguments and attributes.

```gts
<InputGroup as |g|>
  <g.Textarea placeholder="Enter message..." />
  <g.Addon @align="block-end">
    <g.Button>Send</g.Button>
  </g.Addon>
</InputGroup>
```

### g.Text

Text beside the control, in a `<span>` (or `@as`): a prefix (`https://`), a unit (`USD`) or a
count.

### The modifiers

Each part is also a modifier for an element or component of your own. The modifier adds the classes
and attributes of the part, as upstream's `asChild` does. The modifiers are `{{g.input}}` and
`{{g.textarea}}` (each with `name=`), `{{g.addon align=…}}`, `{{g.button variant=… size=… name=…}}`
and `{{g.text}}`. `{{g.control}}` adds only `data-slot="input-group-control"`, for a control that
you style yourself. `inputGroupAddonClasses()`, `inputGroupAddonAttributes()`,
`inputGroupButtonClasses()` and `inputGroupButtonAttributes()` return the same, for code of your
own.

```gts
<InputGroup as |g|>
  <MaskedInput {{g.input name="phone"}} />
  <span {{g.addon align="inline-start"}}>+1</span>
</InputGroup>
```

### Data attributes

| Part     | `class`                                                                 | `data-slot`           | Other                                                                      |
| -------- | ----------------------------------------------------------------------- | --------------------- | -------------------------------------------------------------------------- |
| Group    | `jn-input-group group/input-group`                                      | `input-group`         | `role="group"`, `data-test-jn="input-group"`, `data-test-jn-name`          |
| Input    | `jn-input jn-input-group-input`                                         | `input-group-control` | Input's `data-test-jn="input"`                                             |
| Textarea | `jn-textarea jn-input-group-textarea`                                   | `input-group-control` | Textarea's `data-test-jn="textarea"`                                       |
| Addon    | `jn-input-group-addon jn-input-group-addon-align-<align>`               | `input-group-addon`   | `role="group"`, `data-align`, `data-test-jn-part="addon"`                  |
| Button   | Button's, and `jn-input-group-button jn-input-group-button-size-<size>` | `button`              | `data-size` (the group's size), Button's `data-variant` and `data-test-jn` |
| Text     | `jn-input-group-text`                                                   |                       | `data-test-jn-part="text"`                                                 |

Put `data-disabled="true"` on the group to dim its addons with a disabled control, as
upstream's rules look for.

## Keyboard interactions

| Key   | What it does                                                               |
| ----- | -------------------------------------------------------------------------- |
| `Tab` | Moves focus to the control, then through the addons' buttons, in DOM order |

The control is a native input or textarea, so the browser handles editing. That is why the addons go
after it in the DOM. `@align` places them, and focus follows the DOM.

## Accessibility

- The group and each addon are `role="group"`, as upstream's are. Name the control as you name an
  Input: a `<label for>`, `aria-label` or `aria-labelledby`. A placeholder alone is not enough.
- Name an icon-only `g.Button` with `aria-label` (or a `sr-only` span inside it).
- Mark an error with `aria-invalid="true"` on the control. The whole group then gets the destructive
  border and ring, and the control's own ring stays off.

## Testing

`InputGroupHarness` from `@ember-joinery/test-support` drives an `<InputGroup>`: its control,
its addons and their text. Reach its buttons with `find()` or `@child`:

```ts
import { ButtonHarness, InputGroupHarness } from '@ember-joinery/test-support'

const search = new InputGroupHarness('search') // <InputGroup @name="search">
await search.fillIn('shadcn')
await search.read('addonText', 'inline-end').should.equal('12 results')
await search.find(ButtonHarness, 'copy').click()
```

| Member                                 | What it is                                                           |
| -------------------------------------- | -------------------------------------------------------------------- |
| `control`                              | The control: its input, its textarea, or one of your own             |
| `value`, `placeholder`                 | What the control holds, and its placeholder                          |
| `label`, `description`                 | The control's accessible name, and what its `aria-describedby` names |
| `isDisabled`, `isInvalid`, `isFocused` | The control's state                                                  |
| `addons`, `addon(align?)`              | The addons, or the first at `align`                                  |
| `aligns`                               | Each addon's `@align`, in DOM order                                  |
| `addonText(align?)`, `texts`           | An addon's text, and each `g.Text`'s                                 |
| `icons`                                | The icons it shows                                                   |
| `clickAddon(align?)`                   | Clicks an addon, which focuses the input                             |
| `fillIn(text)`, `typeIn(text)`         | Replaces what the control holds, or types after it                   |
| `focus()`, `blur()`                    | Moves focus to the control, or away                                  |

## Changelog

### 2025-10-06 `InputGroup`

Upstream's changelog adds the `min-w-0` class to the `InputGroup` component (see the
[diff](https://github.com/shadcn-ui/ui/pull/8341/files#diff-0e2ee95d0050ca4c5d82339df86c54e14a6739dc4638fdda0eec8f73aebc2da9)).
With it, the group can shrink below the width of its content in a flex row. Joinery's group had this
class from the start. It is in the group's own rule, `.jn-input-group`.

## Upstream

shadcn/ui's [Input Group](https://ui.shadcn.com/docs/components/radix/input-group), from
`apps/v4/registry/bases/radix/ui/input-group.tsx` at shadcn-ui/ui@8ab2771, in the Nova style.
