# Toggle Group

A set of two-state buttons that the user can toggle on or off.

<Example @name="toggle-group-demo" @title="Toggle Group" />

## Installation

```bash
pnpm add @ember-joinery/ember
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add toggle-group
```

It also copies the components that it uses: Toggle.

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { ToggleGroup } from '@ember-joinery/ember'
```

## Usage

```gts
<ToggleGroup @type="single" as |g|>
  <g.Item @value="a">A</g.Item>
  <g.Item @value="b">B</g.Item>
  <g.Item @value="c">C</g.Item>
</ToggleGroup>
```

With `@type="single"`, one item or none is pressed at a time. The value is that item's `@value`
(`''` for none). With `@type="multiple"`, any number of items can be pressed, and the value is an
array. Start it with `@defaultValue`, or own it with `@value` and `@onValueChange`.

## Composition

Use the following composition to build a `ToggleGroup`:

```text
ToggleGroup
├── g.Item
└── g.Item
```

The group yields its items as `g.Item`. It also yields the `g.item` modifier for an element of your
own (`<button type="button" {{g.item value="bold"}}>`). The modifier renders the same.

## Outline

Use `@variant="outline"` for an outline style.

<Example @name="toggle-group-outline" @title="Outline" />

## Size

Use `@size` to change the size of the toggle group.

<Example @name="toggle-group-sizes" @title="Size" />

## Spacing

Use `@spacing` to add spacing between toggle group items.

<Example @name="toggle-group-spacing" @title="Spacing" />

`@spacing` counts Tailwind's spacing steps (0.25rem each). Its default is 2. With `@spacing={{0}}`,
the items join. The corners between them are square, and an outline group has one border between two
items.

## Vertical

Use `@orientation="vertical"` for vertical toggle groups.

<Example @name="toggle-group-vertical" @title="Vertical" />

## Disabled

<Example @name="toggle-group-disabled" @title="Disabled" />

## Custom

A custom toggle group example.

<Example @name="toggle-group-font-weight-selector" @title="Custom" />

The example uses a [Field](/components/field.md) for its layout. A `<label>` cannot label a group.
So the `FieldLabel` has an `id`, and the group points `aria-labelledby` at it. Upstream's group
leaves this off.

## RTL

The group gets its direction from the nearest `dir` (see [Direction](/primitives/direction.md)), or
from `@dir`. Right to left, the items run from the right. The left arrow moves forward. Joined items
square off the corners on their own sides.

<Example @name="toggle-group-rtl" @title="RTL" @dir="rtl" />

## API Reference

### ToggleGroup

| Argument         | Type                         | Default        | What it does                                                |
| ---------------- | ---------------------------- | -------------- | ----------------------------------------------------------- |
| `@type`          | `"single" \| "multiple"`     |                | One item pressed at a time, or any number                   |
| `@defaultValue`  | `string \| string[]`         | `''`, `[]`     | The first value, uncontrolled                               |
| `@value`         | `string \| string[]`         |                | The value, controlled                                       |
| `@onValueChange` | `(value) => void`            |                | Called with each new value                                  |
| `@variant`       | `"default" \| "outline"`     |                | Every item's variant                                        |
| `@size`          | `"default" \| "sm" \| "lg"`  |                | Every item's size                                           |
| `@spacing`       | `number`                     | `2`            | The space between items, in spacing steps; `0` joins them   |
| `@orientation`   | `"horizontal" \| "vertical"` | `"horizontal"` | Which way the items run, and which arrows move between them |
| `@disabled`      | `boolean`                    | `false`        | Whether no item can be pressed                              |
| `@rovingFocus`   | `boolean`                    | `true`         | Whether the items share one tab stop                        |
| `@loop`          | `boolean`                    | `true`         | Whether the arrows wrap round                               |
| `@dir`           | `"ltr" \| "rtl"`             | the document's | The text direction                                          |
| `@as`            | tag name                     | `div`          | The tag to render                                           |
| `@name`          | `string`                     |                | Its name, for `ToggleGroupHarness` (`data-test-jn-name`)    |

It yields `g.Item`, `g.item`, `g.value` and `g.isPressed(value)`.

### g.Item

| Argument    | Type                        | Default     | What it does                           |
| ----------- | --------------------------- | ----------- | -------------------------------------- |
| `@value`    | `string`                    |             | Its value, unique in the group         |
| `@disabled` | `boolean`                   | `false`     | Whether it cannot be pressed           |
| `@variant`  | `"default" \| "outline"`    | `"default"` | Its variant, when the group gives none |
| `@size`     | `"default" \| "sm" \| "lg"` | `"default"` | Its size, when the group gives none    |
| `@as`       | tag name                    | `button`    | The tag to render                      |

It yields whether it is pressed. `{{g.item value=… disabled=… variant=… size=…}}` is the same on
your own element. `toggleGroupItemClasses()` and `toggleGroupItemAttributes()` return its look.

### Data attributes

| Part  | `class`                                                                         | Data attributes                                                                                             |
| ----- | ------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------- |
| Group | `jn-toggle-group group/toggle-group`                                            | `data-slot="toggle-group"`, `data-variant`, `data-size` (when given), `data-spacing`, `data-orientation`    |
| Item  | `jn-toggle-group-item`, and a [Toggle's](/components/toggle.md#data-attributes) | `data-slot="toggle-group-item"`, `data-variant`, `data-size`, `data-spacing`, `data-state`, `data-disabled` |

The group also has `data-test-jn="toggle-group"` and `data-test-jn-name`. Each item has
`data-test-jn-part="item"` and `data-test-jn-value`, its `@value`.

## Keyboard interactions

| Key                       | What it does                                            |
| ------------------------- | ------------------------------------------------------- |
| `Tab`                     | Moves focus to the pressed item (or the first), and out |
| `ArrowRight`, `ArrowLeft` | Moves to the next or previous item, horizontally        |
| `ArrowDown`, `ArrowUp`    | Moves to the next or previous item, vertically          |
| `Home`, `End`             | Moves to the first or last item                         |
| `Enter`, `Space`          | Presses the focused item                                |

The items share one tab stop (a [roving tabindex](/primitives/roving-focus.md)), and the arrows
wrap round. Right to left, left and right swap. Upstream's arrows move along either axis, because
its wrapper does not pass `orientation` on to Radix. Joinery's arrows follow `@orientation`, as
Radix's own Toggle Group does, and as APG's toolbar pattern asks.

## Accessibility

- The group is a `role="group"`. Give it an `aria-label` when its purpose is not clear from the
  content around it.
- A `multiple` group's items are toggle buttons (`aria-pressed`). A `single` group's are radios
  (`role="radio"` and `aria-checked`), as Radix's.
- An icon-only item needs `aria-label`.
- Upstream's Custom example draws the pressed item's caption and the `<code>` in its description
  in `--muted-foreground` on `--muted`. Their contrast is about 4.3:1 in the light Neutral theme.
  That is under the 4.5:1 that WCAG AA asks of small text. Joinery keeps upstream's
  colours. To meet AA, darken that text in your own CSS. For example, give `.text-muted-foreground`
  inside `[data-state="on"]` the declaration `color: var(--foreground)`.

## Testing

`ToggleGroupHarness` from `@ember-joinery/test-support` drives a `<ToggleGroup>`:

```ts
import { ToggleGroupHarness } from '@ember-joinery/test-support'

const format = new ToggleGroupHarness('format') // <ToggleGroup @name="format">
await format.toggle('bold')
await format.read('value').should.eql(['bold'])
```

| Member                       | What it is                                     |
| ---------------------------- | ---------------------------------------------- |
| `value`                      | The values of the items pressed, in order      |
| `itemValues`                 | Every item's value, in order                   |
| `items`, `item(value)`       | The items' elements                            |
| `type`                       | `single` (its items are radios) or `multiple`  |
| `isPressed(value)`           | Whether an item is pressed                     |
| `isDisabled(value?)`         | Whether an item, or every item, is disabled    |
| `label(value)`               | An item's name                                 |
| `orientation`                | `horizontal` or `vertical`                     |
| `variant`, `size`, `spacing` | The group's `@variant`, `@size` and `@spacing` |
| `tabStop`, `focused`         | The item Tab lands on, and the one with focus  |
| `toggle(value)`              | Presses an item, as a click does               |
| `focus(value)`, `press(key)` | Focuses an item; presses a key where focus is  |

## Upstream

shadcn/ui's [Toggle Group](https://ui.shadcn.com/docs/components/radix/toggle-group), from
`apps/v4/registry/bases/radix/ui/toggle-group.tsx` at shadcn-ui/ui@8ab2771, in the Nova style.
Upstream's changelog: on 2026-05-17, the default `spacing` changed from `0` to `2`. So items have
space between them by default. Use `@spacing={{0}}` for connected items.
