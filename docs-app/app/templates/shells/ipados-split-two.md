# Tablet split view, two columns

A tablet app frame with two columns: a sidebar of collections, and a detail.

<Example @name="ipados-split-two" @title="ipados-split-two" @block={{true}} @blockHeight={{800}} />

A [Split View](/components/split-view.md) fills the window, in its `tile` mode. The sidebar is a
list of collections in three groups. The detail is the list of the collection that the user picks,
or an [Empty](/components/empty.md) state. Each column has its own
[Navigation Bar](/components/navigation-bar.md) with a large title, and scrolls below it. The bar of
the detail holds the button that hides and shows the sidebar.

The shell has the structure of a tablet app, with Joinery's theme and the icons of lucide. Pick 375
to see the shell on a phone. Press Glass to see the shell as glass.

## Installation

No package exports the shells. Copy the files of the shell into your app. The Template tab shows
each file. The Copy button copies all the files. The shell uses `@ember-joinery/ember` and the
icons of lucide:

```bash
pnpm add @ember-joinery/ember lucide
```

The shell uses Tailwind utilities for its layout. See
[Installation](/getting-started/installation.md) for a Tailwind app.

## Files

| File                                   | What it is                                                         |
| -------------------------------------- | ------------------------------------------------------------------ |
| `ipados-split-two.gts`                 | The page: the split view, the two bars, and the current collection |
| `ipados-split-two/collection-list.gts` | `CollectionList`: the groups of links in the sidebar               |
| `ipados-split-two/plant-list.gts`      | `PlantList`: the rows of the detail, or the empty state            |
| `ipados-split-two/data.ts`             | The sample data: the collections and the plants                    |

The page keeps the current collection in a tracked property, `collection`. Each link calls
`open`, which sets the collection and shows the detail column.

The example sets `@cookieName={{false}}`, so the previews of this guide do not share their
state. Remove it in your app. The view then keeps its visibility and the width of the sidebar
in a cookie.

## Phone mode

This shell uses the **stack** of the Split View. A view narrower than 768px shows one column at a
time. The sidebar is the first screen. A link shows the detail. The bar of the detail then has a
back button in the place of the sidebar toggle.

The view measures its own width, not the width of the window. The links and the buttons in the bars
are 44px high.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your
app (see [Materials](/getting-started/materials.md)). The bar of each column is a material, and
its column scrolls below it. The bar of the sidebar has the colour of the sidebar
(`--jn-material-color: var(--sidebar)`). The sidebar column is not a second material, because
a material must not be inside a material. The scroll edges are `soft`.

## With the router

In an app with a router, each collection is a route. Remove `collection` and `open`. Put
`{{outlet}}` in the detail. Make each link a `LinkTo`:

```gts
<LinkTo
  @route="collection"
  @model={{collection.id}}
  class="…"
  {{on "click" (fn view.showColumn "detail")}}
>
  {{collection.name}}
</LinkTo>
```

`LinkTo` sets `aria-current="page"` on the link of the current route. Keep the call of
`view.showColumn`, so that a narrow view goes to the detail.

## Accessibility

- The sidebar is a `<nav>` with the name `Collections`. The detail is the one `<main>`.
- The title in the bar of the detail is the one `<h1>`. The title of the sidebar is an `<h2>`.
  Each large title is a visual copy, with `aria-hidden="true"`.
- The link of the current collection has `aria-current="page"`.
- The sidebar toggle has `aria-expanded` and a name. The line between the columns is a
  `role="separator"` that the arrow keys move.
- A narrow view hides the column that it does not show from assistive technology.
- Where the browser has no scroll-driven animations, each bar always shows its title.

## Testing

The test of the shell uses `SplitViewHarness` as a page object. The children of the page object are
a `NavigationBarHarness` for each bar. See the Test tab. The test covers the collections, the
sidebar toggle, the stack at 375px, the right-to-left layout and the materials.
