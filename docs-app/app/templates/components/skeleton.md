# Skeleton

Use it to show a placeholder while content loads.

<Example @name="skeleton-demo" @title="Skeleton" />

## Installation

```bash
pnpm add @ember-joinery/ember
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add skeleton
```

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { Skeleton } from '@ember-joinery/ember'
```

## Usage

```gts
<Skeleton class="h-[20px] w-[100px] rounded-full" />
```

A skeleton has no size of its own. In a Tailwind app, give it a size with utility classes, as here.
Or use your own CSS, which wins over Joinery's (its rules are in the `joinery` layer).

## Avatar

<Example @name="skeleton-avatar" @title="Avatar" />

## Card

Skeletons in a [card](/components/card.md), in place of its title, description and image.

<Example @name="skeleton-card" @title="Card" />

## Text

<Example @name="skeleton-text" @title="Text" />

## Form

<Example @name="skeleton-form" @title="Form" />

## Table

<Example @name="skeleton-table" @title="Table" />

## RTL

Inside an element with `dir="rtl"`, skeletons lay out from right to left (see
[Direction](/primitives/direction.md)).

<Example @name="skeleton-rtl" @title="RTL" @dir="rtl" />

## API Reference

### Skeleton

| Argument | Type     | Default | What it does                                          |
| -------- | -------- | ------- | ----------------------------------------------------- |
| `@as`    | tag name | `div`   | The tag to render, such as `span` in a line of text   |
| `@name`  | `string` |         | Its name, for `SkeletonHarness` (`data-test-jn-name`) |

It yields its block and takes attributes. Upstream's has no `asChild`, so there is no modifier.

### Data attributes

| Attribute           | Value         |
| ------------------- | ------------- |
| `class`             | `jn-skeleton` |
| `data-slot`         | `skeleton`    |
| `data-test-jn`      | `skeleton`    |
| `data-test-jn-name` | its `@name`   |

It is a rounded block in the theme's `--muted` (`rounded-md` in Nova; each style has its own
radius). It pulses with `animate-pulse`.

## Keyboard interactions

A skeleton takes no focus and has no keys.

## Accessibility

- A skeleton is a picture of the layout to come. It says nothing to assistive technology. While the
  region that is loading shows skeletons, mark it with `aria-busy="true"`. When the content arrives,
  remove that attribute (or announce the result in a live region).
- The pulse is a CSS animation. To stop it, add your own `prefers-reduced-motion` rule.

## Testing

`SkeletonHarness` from `@ember-joinery/test-support` finds a skeleton
(`data-test-jn="skeleton"`). It has no ARIA, so a test counts and measures them:

```ts
import { SkeletonHarness } from '@ember-joinery/test-support'

await SkeletonHarness.read('findAll').should.have.length(3)
await new SkeletonHarness('avatar').read('width').should.equal(48)
```

| Member      | What it is                         |
| ----------- | ---------------------------------- |
| `width`     | Its laid-out width, in CSS pixels  |
| `height`    | Its laid-out height, in CSS pixels |
| `isPulsing` | Whether its animation runs         |

## Upstream

shadcn/ui's [Skeleton](https://ui.shadcn.com/docs/components/radix/skeleton), from
`apps/v4/registry/bases/radix/ui/skeleton.tsx` at shadcn-ui/ui@8ab2771, in the Nova style.
