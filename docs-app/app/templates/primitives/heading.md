# Heading

The `<Heading>` component matches the `<h1>` through `<h6>` [section
heading](https://developer.mozilla.org/en-US/docs/Web/HTML/Reference/Elements/Heading_Elements)
elements. It finds the **level** _automatically_, from how the DOM has rendered. It is
ember-primitives' `Heading`.

Distributed teams can then produce correct section heading levels. They do not need to know
where their work renders in the document. This also helps design system teams. For them, it is
_not possible_ to know the correct heading level ahead of time.

## Usage

In your app, a `<section>`, `<article>`, `<aside>` or `<nav>` element marks where the section
heading changes its level. On this page, the demo's first heading is an `h3`. This is because
the page already has an `h1`, and this section (Usage) uses an `h2`. On its own, as in its test,
it starts at `h1`.

<Example @name="heading-demo" @title="Headings in sections" />

```gts
import { Heading } from '@ember-joinery/primitives/heading'

<template>
  <Heading>Settings</Heading>
  {{! <h1> at the top of the page }}
  <section>
    <Heading>Profile</Heading>
    {{! <h2> }}
  </section>
</template>
```

A heading is one level below the nearest heading before it in the section around it. When there
is none, it is an `h1`. `<section>`, `<article>`, `<aside>` and `<nav>` start a section. The
search looks inside a `<header>`, `<footer>` or `<main>`, because it usually holds its section's
heading.

The search passes through a section with no heading of its own. Thus the level does not start
again at `h1`. The heading finds its level once, when it first renders, from the document as it
is then. The level stops at `h6`.

## Heading level

`<Heading>` uses `getSectionHeadingLevel(node)`, and you can use it for headings of your own. It
tells which level, 1 to 6, belongs at a node in the document. The search starts at a text node
that renders immediately before the heading, all in one render. This is upstream's own heading,
written with it:

<Example @name="heading-custom" @title="A heading of your own" />

`{ startAt }` is the level to use when nothing above the node sets one (default 1). It does not
lower a level that the document sets. The function keeps its first answer for a node. So ask
only after the node is in its final place.

## API

| Argument | Type     | What it does              |
| -------- | -------- | ------------------------- |
| `@name`  | `string` | Its name, for its harness |

Attributes go on the heading. The module also exports `getSectionHeadingLevel(node, options?)`
and the `HeadingLevel` type (`1 | 2 | 3 | 4 | 5 | 6`).

### From ember-primitives

It is the same component, with the same algorithm as its `which-heading-do-i-need` package. It
is in `@ember-joinery/primitives/heading`, with no dependency. A heading below an `h6` is an
`h6`. ember-primitives' would be an `h7`, which is not an element. The search also works in an
iframe and from a node at the top of a shadow root.

## Accessibility

Screen reader users move through a page by its headings, so their levels matter. Each section's
heading is one level below the heading of the section around it. `<Heading>` keeps them correct
wherever you use a component.

## Testing

`HeadingHarness` reads the level that it chose. A Heading wraps its text, so it is a wrapper for
the harnesses (`data-test-jn-wrapper`). A part inside it still belongs to the component around
it. A Heading can be a part itself (`<Heading data-test-jn-part="title">`).

```ts
import { HeadingHarness } from '@ember-joinery/test-support'

const title = new HeadingHarness('title') // <Heading @name="title">
title.level // 2
title.text
```
