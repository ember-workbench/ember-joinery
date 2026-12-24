# Direction

Joinery supports right-to-left layouts. Components use logical properties. Their arrow keys
follow the text direction. `DirectionProvider` sets the direction for everything inside it, as
Radix's and shadcn's do. A component reads it with `getDirection`.

<Example @name="direction-provider" @title="Switching direction" />

## Usage

```gts
import { DirectionProvider } from '@ember-joinery/primitives/direction'

<template>
  <DirectionProvider @dir="rtl">
    {{! every component in here lays out, and moves with the arrow keys, right to left }}
  </DirectionProvider>
</template>
```

For a whole right-to-left app, set `dir="rtl"` on `<html>` as well, as shadcn's docs do. The
provider is for a part of a page that differs from the rest.

The provider renders a `<div dir>` with `display: contents`, so it adds no box to the layout.
Inside phrasing content, such as a `<p>` or a `<button>`, a `<div>` is not allowed. There, give
it `@as="span"`. It sets `display` through the CSSOM, not a `style` attribute. Thus a strict
Content Security Policy does not block it.

Components do not need a context to find it. They read the direction from the document where
they are. Thus it also applies to content in the top layer, such as an open popover. (Radix's
provider renders no element. This one needs an element to hold `dir`.)

```ts
import { getDirection, isRTL } from '@ember-joinery/primitives/direction'

getDirection(element) // 'rtl' or 'ltr', from the nearest dir (dir="auto" too)
getDirection(element, this.args.dir) // a component's own @dir wins
isRTL(element)
```

## API

| Argument     | Type             | Default | What it does                                   |
| ------------ | ---------------- | ------- | ---------------------------------------------- |
| `@dir`       | `'ltr' \| 'rtl'` | `ltr`   | The direction of everything inside             |
| `@direction` | `'ltr' \| 'rtl'` |         | The same, by the name shadcn uses; it wins     |
| `@as`        | tag name         | `div`   | The tag to render (`span` in phrasing content) |

It yields the direction. Its element takes attributes, and has `data-slot="direction-provider"`.

## Testing

The provider wraps content. So, like `VisuallyHidden`, it is not a component root for the
harnesses, and it has no harness. A part inside it still belongs to the component around it.
Test the direction where it matters, in the content. Use a component's harness, or
`getDirection` on its element, as the example's test does.

## Upstream

shadcn's [Direction](https://ui.shadcn.com/docs/components/direction) and Radix's
[Direction Provider](https://www.radix-ui.com/primitives/docs/utilities/direction-provider).
`useDirection()` becomes `getDirection(element)`.
