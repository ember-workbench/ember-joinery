# IncrementalEach

A replacement for `{{#each}}` that needs no code change. It renders a collection one batch at a
time, in the browser's idle periods. It is ember-primitives' `IncrementalEach`.

Every item ends up in the DOM. Thus browser find (Ctrl+F / Cmd+F), anchor links, screen readers,
print and SEO all work on the full list. Between batches, it yields the main thread. Thus the
page stays responsive while the rest of the list fills in. Clicks, scrolling and hover effects
keep working.

Use it for containers that do not scroll, or wherever a virtual (windowed) list does not apply.
Examples are items of different heights, lists that grow the page, and surfaces that need every
row indexable. For a fixed-size scrollable viewport with a known item size, a virtual list uses
less memory and DOM.

## Usage

The demo renders 20,000 rows in batches of 400. To see that every row is real DOM, use Ctrl+F /
Cmd+F to search for any row number. Toggle the button to unmount and re-mount the list. Each
"Show" brings back the first batch in the same paint (in `sync` mode). Then the rest streams in.

<Example @name="incremental-each-demo" @title="20,000 rows" />

```gts
import { IncrementalEach } from '@ember-joinery/primitives/incremental-each'

<template>
  <ul>
    <IncrementalEach @items={{this.items}} @batchSize={{50}} @initial="sync" as |item index|>
      <li>{{index}}: {{item}}</li>
    </IncrementalEach>
  </ul>
</template>
```

It renders no element of its own. Do not nest one inside another. Each level waits for its own
batches, so inner rows seem to flicker in with missing content. If you have nested loops, make
only the outermost one an `<IncrementalEach>`. Leave the deeper ones as `{{#each}}`.

## API

| Argument     | Type               | Default | What it does                                                                     |
| ------------ | ------------------ | ------- | -------------------------------------------------------------------------------- |
| `@items`     | `readonly T[]`     |         | The items. A new array (a new identity) starts again from the first batch        |
| `@batchSize` | `number`           | `50`    | How many items each batch adds; more than 0                                      |
| `@initial`   | `'sync' \| 'lazy'` | `sync`  | `sync`: the first batch is in the first paint. `lazy`: it waits a batch, too     |
| `@onDone`    | `() => void`       |         | Called once every item has rendered, again for each new `@items`, never for none |

It yields each item and its index in `@items`, as `{{#each}}` does. A change to one item (a
tracked property on it) re-renders that item only.

### From ember-primitives

It is the same component. It needs no `ember-resources`. When `@items` goes back to an array
that it showed before, it calls `@onDone` again.

## Testing

`IncrementalEach` holds a test waiter while batches are pending. Thus `await render(...)` and
`await settled()` both wait for every batch. Tests can then check the whole list, as with
`{{#each}}`. It has no harness of its own, on purpose, because it renders no element to find.
Its rows are the parts of the component around it. Read them through that component's harness.
For a list of your own, use a small `Harness` subclass, as the example's test does.
