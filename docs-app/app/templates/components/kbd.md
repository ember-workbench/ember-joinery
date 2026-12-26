# Kbd

Shows textual user input from the keyboard.

<Example @name="kbd-demo" @title="Kbd" />

## Installation

```bash
pnpm add @ember-joinery/ember
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add kbd
```

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the components where you use them:

```gts
import { Kbd, KbdGroup } from '@ember-joinery/ember'
```

## Usage

```gts
<Kbd>Ctrl</Kbd>
```

## Composition

Use the following composition to build `Kbd` and `KbdGroup`:

```text
Kbd
KbdGroup
├── Kbd
└── Kbd
```

## Group

Use the `KbdGroup` component to group keyboard keys together.

<Example @name="kbd-group" @title="Group" />

## Button

Use the `Kbd` component inside a [`Button`](/components/button.md) to show a keyboard key inside a
button. Mark its side with `data-icon`, as you mark the side of an icon.

<Example @name="kbd-button" @title="Button" />

## Tooltip

You can use the `Kbd` component inside a `Tooltip` component to show a tooltip with a keyboard key.

<Example @name="kbd-tooltip" @title="Tooltip" />

## Input Group

To show a keyboard key inside an input group, use the `Kbd` component in an
[Input Group](/components/input-group.md)'s addon (`g.Addon`).

<Example @name="kbd-input-group" @title="Input Group" />

## Shortcuts from a string

Joinery's primitives also have [`KeyCombo`](/primitives/keys.md), ember-primitives' shortcut
component. It splits `"ctrl+k"` into its keys, and shows the Mac's keys (`"⌘+k"`) on a Mac. It has
no styles. `Kbd` and `KbdGroup` are the styled keys.

## RTL

Inside an element with `dir="rtl"` (see [Direction](/primitives/direction.md)), the keys of a group
run from right to left. A key in a button takes the side that its `data-icon` names in that
direction.

<Example @name="kbd-rtl" @title="RTL" @dir="rtl" />

## API Reference

### Kbd

Use the `Kbd` component to show a keyboard key.

| Argument | Type     | Default | What it does                                     |
| -------- | -------- | ------- | ------------------------------------------------ |
| `@as`    | tag name | `kbd`   | The tag to render                                |
| `@name`  | `string` |         | Its name, for `KbdHarness` (`data-test-jn-name`) |

```gts
<Kbd>Ctrl</Kbd>
```

### KbdGroup

Use the `KbdGroup` component to group `Kbd` components together.

| Argument | Type     | Default | What it does                                          |
| -------- | -------- | ------- | ----------------------------------------------------- |
| `@as`    | tag name | `kbd`   | The tag to render                                     |
| `@name`  | `string` |         | Its name, for `KbdGroupHarness` (`data-test-jn-name`) |

```gts
<KbdGroup>
  <Kbd>Ctrl</Kbd>
  <Kbd>B</Kbd>
</KbdGroup>
```

Both yield their block and take attributes. Upstream's have no `asChild`, so there is no
modifier.

### Data attributes

| Part     | `class`        | `data-slot` | `data-test-jn` |
| -------- | -------------- | ----------- | -------------- |
| Kbd      | `jn-kbd`       | `kbd`       | `kbd`          |
| KbdGroup | `jn-kbd-group` | `kbd-group` | `kbd-group`    |

Each carries its `@name` as `data-test-jn-name`. An icon in a key without a `size-` class draws at
`size-3`.

## Keyboard interactions

Keys are visual only. A `Kbd` takes no focus and lets presses through (`pointer-events: none`). So a
key inside a button is part of the button.

## Accessibility

- A `<kbd>` is what assistive technology and browsers expect for keyboard input. A `<kbd>` of
  `<kbd>`s (a `KbdGroup`) is one input of several keys.
- Screen readers read symbols such as `⌘` and `⏎` by their names. Some screen readers do not know
  those names. Where it matters, give the key a name: `<Kbd aria-label="Command">⌘</Kbd>`.
- In the default light theme, upstream's colours (`--muted-foreground` on `--muted`) give about
  4.3:1. They range from 3.9:1 in Olive to 4.5:1 in Mauve. WCAG AA needs 4.5:1 for the 12px text of
  the keys. Joinery's keys add a fifth of `--foreground` to that colour. This gives 4.5:1 or more in
  every base colour, light and dark. A key in a tooltip keeps the colours of the tooltip. The tests
  audit the keys in all 14 themes.

## Testing

`KbdHarness` and `KbdGroupHarness` from `@ember-joinery/test-support` find a key
(`data-test-jn="kbd"`) and a group (`data-test-jn="kbd-group"`):

```ts
import { ButtonHarness, KbdGroupHarness, KbdHarness } from '@ember-joinery/test-support'

await new ButtonHarness().find(KbdHarness).read('label').should.equal('⏎')
const bold = new KbdGroupHarness('bold')
await bold.read('keys').should.eql(['Ctrl', 'B'])
```

| Harness           | Member  | What it is                                         |
| ----------------- | ------- | -------------------------------------------------- |
| `KbdHarness`      | `label` | The key's label, as shown                          |
| `KbdGroupHarness` | `keys`  | Each key's label, in order                         |
|                   | `kbds`  | Each key's `KbdHarness`, in order                  |
|                   | `label` | Everything it shows, keys and what is between them |

## Upstream

shadcn/ui's [Kbd](https://ui.shadcn.com/docs/components/radix/kbd), from
`apps/v4/registry/bases/radix/ui/kbd.tsx` at shadcn-ui/ui@8ab2771, in the Nova style.
