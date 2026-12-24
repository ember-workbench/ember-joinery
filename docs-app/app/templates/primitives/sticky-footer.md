# Sticky Footer

A common UI pattern is a footer area at the bottom of the page. With little content on the page,
the footer always sticks to the bottom of the window. With a lot of content, the page scrolls,
and the content pushes the footer out of the frame. The footer is not "main" content on the
page. It is usually more "reference" material, or it serves for navigation.

This component gives this layout with CSS and markup only. It is ember-primitives'
`StickyFooter`.

<Example @name="sticky-footer-demo" @title="Add content to push the footer down" />

## Example: perma sticky / revealing footer

In this example, there is an extra footer at the bottom. The sticky footer always shows above
it. When you scroll to the bottom, more information shows.

<Example @name="sticky-footer-revealing" @title="A footer that reveals more" />

## Features

- Footer sticks to the bottom of the window when there is less than a screen's worth of content
- Footer sits below the content when there is enough content to overflow the containing element
  / body

## Usage

```gts
import { StickyFooter } from '@ember-joinery/primitives/sticky-footer'

<template>
  <StickyFooter>
    <:content>
      content here
    </:content>
    <:footer>
      footer content here
    </:footer>
  </StickyFooter>
</template>
```

The wrapper, which has the attributes, scrolls and fills its parent (`height: 100%`). Thus the
parent needs a height or a max-height. Inside it, a grid at least as tall gives the content the
space that the footer does not take. Each element has an attribute for your CSS:

```css
/* the wrapper, which scrolls: the element with the attributes */
[data-jn-sticky-footer]
  /* the grid that holds both <:content> and <:footer> */
  [data-jn-sticky-footer-container]
  /* the <:content> block's element */
  [data-jn-sticky-footer-content]
  /* the <:footer> block's element */
  [data-jn-sticky-footer-footer]
```

The rules are in `@layer joinery` at no specificity, so your CSS wins. In CSS layers of your
own, your CSS wins once `joinery` comes before them (see [layout
rules](/primitives/index.md#layout-rules-and-your-css-layers)).

## API

| Argument | Type     | What it does              |
| -------- | -------- | ------------------------- |
| `@name`  | `string` | Its name, for its harness |

| Block        | What it holds                                                 |
| ------------ | ------------------------------------------------------------- |
| `<:content>` | The content, which scrolls; a page's `<main>` belongs in here |
| `<:footer>`  | The footer; a `<footer>` belongs in here                      |

It has no state.

### From ember-primitives

It is the same component. ember-primitives' elements have BEM classes
(`ember-primitives__sticky-footer__wrapper`…) from a CSS file that its module imports. Joinery's
elements have `data-jn-sticky-footer-*` attributes, and their rules come with the component. Its
attributes go on the wrapper, as in ember-primitives.

## Accessibility

This component gives no accessibility patterns. Whether to use `<main>` and `<footer>` depends
on what the StickyFooter is for.

## Testing

`StickyFooterHarness` finds the content and the footer, and says where the footer is. A
StickyFooter wraps your content, so it is a wrapper for the harnesses (`data-test-jn-wrapper`).
A part inside it still belongs to the component around it.

```ts
import { StickyFooterHarness } from '@ember-joinery/test-support'

const layout = new StickyFooterHarness()
layout.content // the <:content> block's element; footer, the <:footer> block's
layout.overflows // whether it scrolls
layout.isFooterAtBottom // at the bottom of the view
layout.isFooterVisible
await layout.scrollToEnd() // also scrollToTop()
```
