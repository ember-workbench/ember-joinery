# Signup

A simple signup form.

<Example @name="signup-01" @title="signup-01" @block={{true}} @blockHeight={{930}} />

## Installation

Blocks are not in a package. Copy the block's files into your app. Its Template tab shows every
file, and Copy takes them all. The block uses
`@ember-joinery/ember`:

```bash
pnpm add @ember-joinery/ember
```

It also uses Tailwind's utilities for its layout, as upstream's does. See
[Installation](/getting-started/installation.md) for a Tailwind app.

## Files

| File                        | What it is                                                                                                       |
| --------------------------- | ---------------------------------------------------------------------------------------------------------------- |
| `signup-01.gts`             | The page: the form, centred, no wider than `max-w-sm`                                                            |
| `signup-01/signup-form.gts` | `SignupForm`: a [Card](/components/card.md) around four described [Fields](/components/field.md) and the buttons |

`SignupForm` puts your attributes on its Card, as upstream's spreads its props there.

## Accessibility

- Each [Input](/components/input.md) gets its name from its `FieldLabel`, and its description
  from the `FieldDescription` under it. Every input is `required`.

## Testing

The block's test drives it with `CardHarness`, `FieldGroupHarness`, `FieldHarness`,
`InputHarness` and `ButtonHarness` (see its Test tab).

## Upstream

shadcn/ui's [`signup-01`](https://ui.shadcn.com/blocks/signup) block, from
`apps/v4/registry/bases/radix/blocks/signup-01` at shadcn-ui/ui@8ab2771, in the Nova style.
