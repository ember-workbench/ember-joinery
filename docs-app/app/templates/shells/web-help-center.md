# Help center

A help center: a search, categories, popular articles and questions.

<Example @name="web-help-center" @title="web-help-center" @block={{true}} @blockHeight={{800}} />

The shell is an [App Shell](/components/app-shell.md) without a sidebar. The header has the product
name and a "Contact support" [Button](/components/button.md). The home screen has a hero with a
large search [Input](/components/input.md), and a grid of category cards. Each card is an outline
[Item](/components/item.md) that is a link. The screen also has a list of popular articles, and the
frequently asked questions in an [Accordion](/components/accordion.md). A category shows its
articles in a [Page](/components/page.md) with a [Breadcrumb](/components/breadcrumb.md) and a back
button.

Pick 375 to see the shell on a phone. Press Glass to see the shell as glass.

## Installation

No package exports the shells. Copy the files from the Template tab into your app. The
shell uses these packages:

```bash
pnpm add @ember-joinery/ember lucide
```

The shell uses Tailwind utilities for its layout. See
[Installation](/getting-started/installation.md) for a Tailwind app.

## Files

| File                                | What it is                                                           |
| ----------------------------------- | -------------------------------------------------------------------- |
| `web-help-center.gts`               | The page: the shell, the header, the footer and the current screen   |
| `web-help-center/help-home.gts`     | `HelpHome`: the hero, the categories, the articles and the questions |
| `web-help-center/category-page.gts` | `CategoryPage`: a `Page` with the back button and the breadcrumb     |
| `web-help-center/article-list.gts`  | `ArticleList`: a list of links to articles                           |
| `web-help-center/data.ts`           | The categories, the popular articles, the questions and the search   |

While the search has text, the results replace the categories and the popular articles. The
`search` function in `data.ts` looks in the titles. Replace it with your search service.

## Phone mode

This shell uses the **stack** mode, with no tab bar, because it has one top-level section. The
screens are the same, in one column. A category is a screen of its own. The back button in
the `Page`'s `Nav` returns to the home screen. Each link and each button is 44px tall.

## Glass

The header is a sticky material, and the page scrolls below it. The footer is content: it is
not sticky and it is not a material (`@material={{false}}`). See
[Materials](/getting-started/materials.md).

## With the router

Make the home screen the index route and each category a route with a dynamic segment. Replace
the breadcrumb's link and the back button with a `LinkTo`. For a category card, put the `LinkTo`
round an `Item` that is not a link itself:

```gts
<LinkTo @route="help.category" @model={{category.id}} class="…">
  <Item @variant="outline" as |i|>…</Item>
</LinkTo>
```

Keep the search text in a query parameter, so a reader can share a search.

## Accessibility

- Each screen has one `<h1>`. On a category page, the heading is the name of the category. On the
  home screen, the heading is "How can we help?"
- The categories are a `<nav>` with the name `Categories`. The breadcrumb is a `<nav>` too, and
  its last item is the current page.
- The search input has a name. The results are in a polite live region, so a screen reader
  says when they change.
- The back button has a name. Each question is a button with `aria-expanded`.
- The header and the footer are the page's `<header>` and `<footer>` landmarks.

## Testing

The shell's test uses `AppShellHarness` as the base of a page object. The test also uses
`InputHarness`, `AccordionHarness`, `PageHarness`, `BreadcrumbHarness` and `ButtonHarness`. See the
Test tab. The test covers the home screen, the search and a category's page. It also covers the
stack on a phone at 375px, the right-to-left layout and the materials.
