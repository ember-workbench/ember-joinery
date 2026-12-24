# Hero

The hero pattern shows large content, such as an image or video, with a headline or call to
action. It is ember-primitives' `Hero`.

<Example @name="hero-demo" @title="A hero, sized to the preview" />

## Features

- Covers the full browser height and width. It keeps the correct size on viewports that change
  size, such as on mobile.

## Usage

```gts
import { Hero } from '@ember-joinery/primitives/hero'

<template>
  <Hero>
    content
  </Hero>
</template>
```

The Hero is a `<div>` with `data-jn-hero`, the attributes, and three rules. `width: 100dvw` and
`height: 100dvh` use the dynamic viewport units, which follow a phone's toolbars as they come
and go. `position: relative` means that elements inside can be sticky, or absolutely positioned
along the outside, for example headers and footers. The rules are in `@layer joinery` at no
specificity. Thus a class of yours resizes it, as the example's classes do to fit the preview.

A Tailwind utility is in a layer of its own. It wins when `joinery` comes before that layer, as
in the guide's [Tailwind setup](/getting-started/installation.md#tailwind-apps). See [layout
rules](/primitives/index.md#layout-rules-and-your-css-layers).

## API

| Argument | Type     | What it does              |
| -------- | -------- | ------------------------- |
| `@name`  | `string` | Its name, for its harness |

It has no state.

### From ember-primitives

It is the same component. ember-primitives' rules come from a CSS file that its module imports,
on the class `ember-primitives__hero__wrapper`. Joinery's rules come with the component, on
`data-jn-hero`, and need no import. Its attributes go on the same element.

## Accessibility

This component gives no accessibility patterns. Use `<main>`, `<header>` or `<footer>` inside or
around it, or none, as the purpose of the Hero needs.

## Testing

`HeroHarness` reads its size. A Hero wraps your content, so it is a wrapper for the harnesses
(`data-test-jn-wrapper`). A part inside it still belongs to the component around it.

```ts
import { HeroHarness } from '@ember-joinery/test-support'

const hero = new HeroHarness()
hero.size // { width, height }
hero.fillsViewport // as wide and as tall as the window
```
