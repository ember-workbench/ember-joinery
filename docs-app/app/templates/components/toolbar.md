# Toolbar

A row of controls with one tab stop, in groups.

shadcn/ui has no Toolbar. This is Joinery's own: the WAI-ARIA
[toolbar pattern](https://www.w3.org/WAI/ARIA/apg/patterns/toolbar/), on the primitives'
roving focus.

<Example @name="toolbar-demo" @title="Toolbar" />

## Installation

```bash
pnpm add @ember-joinery/ember
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add toolbar
```

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { Toolbar } from '@ember-joinery/ember'
```

## Usage

```gts
<Toolbar aria-label="Text formatting" as |t|>
  <t.Group aria-label="Style">
    <Button @variant="ghost" @size="icon" aria-label="Bold" {{t.item}}>…</Button>
  </t.Group>
  <t.Separator />
  <t.Spacer />
  <Button {{t.item}}>Share</Button>
</Toolbar>
```

Put `{{t.item}}` on each control. The controls then share one tab stop. `Tab` goes into the toolbar
and out of it in one step. The arrow keys move between the controls. Give a disabled control
`{{t.item focusable=false}}`, so the arrows skip it. Name the toolbar with `aria-label`.

## Vertical

`@orientation="vertical"` makes it a column. The up and down arrows then move focus.

<Example @name="toolbar-vertical" @title="Vertical" />

## Thirds

`Leading`, `Center` and `Trailing` divide the toolbar in three, as in a window's toolbar. The
two ends share the room at each side of the centre, so the centre stays in the middle.

<Example @name="toolbar-thirds" @title="Thirds" />

## RTL

Inside an element with `dir="rtl"`, the toolbar lays out from right to left (see
[Direction](/primitives/direction.md)). The left and right arrows swap.

## API Reference

| Argument       | Type                         | Default      | What it does                                         |
| -------------- | ---------------------------- | ------------ | ---------------------------------------------------- |
| `@orientation` | `"horizontal" \| "vertical"` | `horizontal` | Which way it runs, and which arrows move focus       |
| `@size`        | `"sm" \| "default" \| "lg"`  | `default`    | Its row: 2rem, 2.5rem or 3rem                        |
| `@loop`        | `boolean`                    | `true`       | Whether the arrows go round at the ends              |
| `@dir`         | `"ltr" \| "rtl"`             | the page's   | The text direction                                   |
| `@name`        | `string`                     |              | Its name, for `ToolbarHarness` (`data-test-jn-name`) |

It takes attributes on its `<div role="toolbar">`, such as `aria-label`. It yields:

| Part                            | What it is                                                |
| ------------------------------- | --------------------------------------------------------- |
| `item`                          | The modifier for each control (`focusable=false` to skip) |
| `Group`                         | Controls that belong together: a `role="group"`           |
| `Separator`                     | A line between groups: a `role="separator"`               |
| `Spacer`                        | Empty room that pushes what follows to the end            |
| `Leading`, `Center`, `Trailing` | The thirds of a window's toolbar                          |
| `leading`, `center`, `trailing` | The same, as modifiers for your own elements              |

### Data attributes

| Part      | Attribute          | Value                                        |
| --------- | ------------------ | -------------------------------------------- |
| root      | `class`            | `jn-toolbar`                                 |
| root      | `data-slot`        | `toolbar`                                    |
| root      | `aria-orientation` | its `@orientation`                           |
| root      | `data-size`        | its `@size`                                  |
| root      | `data-test-jn`     | `toolbar`                                    |
| group     | `class`            | `jn-toolbar-group`                           |
| separator | `class`            | `jn-toolbar-separator`                       |
| separator | `aria-orientation` | `vertical` in a horizontal toolbar           |
| spacer    | `class`            | `jn-toolbar-spacer`                          |
| a third   | `class`            | `jn-toolbar-leading`, `-center`, `-trailing` |
| a control | `tabindex`         | `0` on the tab stop, `-1` on the others      |

## Keyboard interactions

| Key                       | What it does                                                   |
| ------------------------- | -------------------------------------------------------------- |
| `Tab`                     | Moves focus into the toolbar, to the control that last had it  |
| `Shift+Tab`               | Moves focus out of the toolbar                                 |
| `ArrowRight`, `ArrowLeft` | In a horizontal toolbar, moves to the next or previous control |
| `ArrowDown`, `ArrowUp`    | In a vertical toolbar, moves to the next or previous control   |
| `Home`                    | Moves to the first control                                     |
| `End`                     | Moves to the last control                                      |

Right to left, the left and right arrows swap.

## Accessibility

- It is a `role="toolbar"` with `aria-orientation`. Name it with `aria-label` or
  `aria-labelledby`. A page with two toolbars needs a name on each.
- Use a toolbar for three or more controls. A text input inside a toolbar uses the arrow keys
  itself, so put it last.
- A group is a `role="group"`. Name it with `aria-label` when its controls belong together.

## Testing

`ToolbarHarness` from `@ember-joinery/test-support` drives a toolbar:

```ts
import { ToolbarHarness } from '@ember-joinery/test-support'

const toolbar = new ToolbarHarness('format') // <Toolbar @name="format">
await toolbar.focus()
await toolbar.press('ArrowRight')
await toolbar.read('focusedLabel').should.equal('Italic')
```

| Member         | What it is                                  |
| -------------- | ------------------------------------------- |
| `label`        | Its accessible name                         |
| `orientation`  | Its `aria-orientation`                      |
| `size`         | Its `@size`                                 |
| `controls`     | Each control's element, in order            |
| `labels`       | Each control's accessible name              |
| `tabStop`      | The control `Tab` goes to, or `null`        |
| `focused`      | The control with focus, or `null`           |
| `focusedLabel` | The name of the control with focus, or `''` |
| `groups`       | Each group's element                        |
| `separators`   | Each separator's element                    |
| `focus()`      | Focuses the toolbar as `Tab` does           |
| `press(key)`   | Presses a key on the control with focus     |
