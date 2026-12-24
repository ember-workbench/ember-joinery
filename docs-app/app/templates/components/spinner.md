# Spinner

An indicator that shows a loading state.

<Example @name="spinner-demo" @title="Spinner" />

## Installation

```bash
pnpm add @ember-joinery/ember lucide
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add spinner
```

It also copies the components that it uses: Icon.

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { Spinner } from '@ember-joinery/ember'
```

## Usage

```gts
<Spinner />
```

## Customization

You copy upstream's Spinner into your app, so you edit it to replace its icon. Joinery's Spinner
comes from the package. So instead, give it the icon to turn with `@icon`. The icon can be any
`lucide` icon, which you import one at a time.

<Example @name="spinner-custom" @title="Customization" />

```gts
import { Loader } from 'lucide'
import { Spinner } from '@ember-joinery/ember'

<template><Spinner @icon={{Loader}} /></template>
```

## Size

Use the `size-*` utility class to change the size of the spinner. Without Tailwind, set its `width`
and `height` in your own CSS. Your CSS wins over Joinery's (its rules are in the `joinery` layer).

<Example @name="spinner-size" @title="Size" />

## Button

Add a spinner to a button to show a loading state. For a start position, put the `<Spinner />`
before the label with `data-icon="inline-start"`. For an end position, put it after the label with
`data-icon="inline-end"`.

<Example @name="spinner-button" @title="Button" />

## Badge

Add a spinner to a [badge](/components/badge.md) to show a loading state. Use
`data-icon="inline-start"` or `data-icon="inline-end"`, as in a button. In a badge, the spinner has
the badge's icon size (`size-3`), as upstream's does.

<Example @name="spinner-badge" @title="Badge" />

## Input Group

A spinner in an [input group](/components/input-group.md)'s addon.

<Example @name="spinner-input-group" @title="Input Group" />

## Empty

A spinner as an [empty state](/components/empty.md)'s media, on its icon tile.

<Example @name="spinner-empty" @title="Empty" />

## RTL

A spinner turns the same way in both directions. In a Button, its `data-icon` side follows the text
(see [Direction](/primitives/direction.md)). In an [Item](/components/item.md), it is on the right,
as the item's media.

<Example @name="spinner-rtl" @title="RTL" @dir="rtl" />

## API Reference

### Spinner

| Argument | Type            | Default                 | What it does                                         |
| -------- | --------------- | ----------------------- | ---------------------------------------------------- |
| `@icon`  | a `lucide` icon | lucide's `LoaderCircle` | The icon it turns (upstream's `Loader2Icon`)         |
| `@label` | `string`        | `"Loading"`             | What it announces                                    |
| `@name`  | `string`        |                         | Its name, for `SpinnerHarness` (`data-test-jn-name`) |

It renders an `<svg>` (an [Icon](/components/icon.md)) and takes attributes on it, such as
`class` and `data-icon`.

### Data attributes

| Attribute           | Value                         |
| ------------------- | ----------------------------- |
| `class`             | `lucide jn-spinner jn-size-4` |
| `data-slot`         | `spinner`                     |
| `role`              | `status`                      |
| `aria-label`        | its `@label`                  |
| `data-test-jn`      | `spinner`                     |
| `data-test-jn-name` | its `@name`                   |

`jn-size-4` styles nothing. It stands for upstream's `size-4` class, which the style sheets' rules
for icons look for (`svg:not([class*='size-'])`). So in a small button, the spinner keeps its own
size, as upstream's does.

## Accessibility

- It has the `status` role and an `aria-label`, so a screen reader announces it. The label is
  `Loading`, unless you give `@label`. Give the label in your page's language.
- In a button, disable the button while it loads (`disabled`), as the examples do.
- The animation is CSS (`animate-spin`). To stop it, add your own `prefers-reduced-motion` rule.

## Testing

`SpinnerHarness` from `@ember-joinery/test-support` finds a spinner (`data-test-jn="spinner"`):

```ts
import { ButtonHarness, SpinnerHarness } from '@ember-joinery/test-support'

const save = new ButtonHarness('save')
await save.find(SpinnerHarness).read('label').should.equal('Loading')
```

| Member  | What it is                                    |
| ------- | --------------------------------------------- |
| `label` | What it announces: `Loading`, or its `@label` |
| `role`  | Its role, `status`                            |

## Upstream

shadcn/ui's [Spinner](https://ui.shadcn.com/docs/components/radix/spinner), from
`apps/v4/registry/bases/radix/ui/spinner.tsx` at shadcn-ui/ui@8ab2771, in the Nova style.
