# Head

`InHead` renders its block into the document's `<head>`, after what is there. It takes the block
out again when it stops rendering. Use it for a page's own stylesheet, its `<meta>` tags, or a
script that loads on demand. It is ember-primitives' `InHead`.

<Example @name="head-stylesheet" @title="A stylesheet while it is wanted" />

## Usage

```gts
import { InHead } from '@ember-joinery/primitives/head'

<template>
  <InHead>
    <meta name="description" content={{@model.summary}} />
    <link rel="canonical" href={{@model.url}} />
  </InHead>
</template>
```

Everything in the block is reactive, like any other template. If you change `@model.summary`,
the `<meta>` changes with it.

## API

`InHead` takes no arguments. Its block is what goes in `<head>`.

## Testing

What `InHead` renders is in `document.head`, not in the test's root element. Look for it there:
`document.head.querySelector('meta[name="description"]')`.
