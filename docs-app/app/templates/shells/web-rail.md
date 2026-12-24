# Web rail

A web app frame with a rail of app icons and a second sidebar for the current app.

<Example @name="web-rail" @title="web-rail" @block={{true}} @blockHeight={{800}} />

The shell is a fullscreen [App Shell](/components/app-shell.md) in its `alt` layout. The sidebar
region runs the full height and holds two tiers. The first tier is a narrow rail of icon links, one
for each app, each with a [Tooltip](/components/tooltip.md). The second tier lists the views of the
current app, and it changes when the app changes.

The header holds the name of the app and its main [Button](/components/button.md). The content is a
[Page](/components/page.md) with a list of [Items](/components/item.md) or an
[Empty](/components/empty.md) state. On a phone, three components replace the rail, the second tier
and the header. They are a [Tab Bar](/components/tab-bar.md), a
[Navigation Stack](/components/navigation-stack.md) and a
[Navigation Bar](/components/navigation-bar.md). Pick 375 to see the shell on a phone. Press Glass
to see the shell as glass.

## Installation

No package exports the shells. Copy the files of the shell into your app. The Template tab shows
each file. The Copy button copies all the files. The shell uses `@ember-joinery/ember`,
`@ember-joinery/primitives` and the icons of lucide:

```bash
pnpm add @ember-joinery/ember @ember-joinery/primitives lucide
```

The shell uses Tailwind utilities for its layout. See
[Installation](/getting-started/installation.md) for a Tailwind app.

## Files

| File                     | What it is                                                         |
| ------------------------ | ------------------------------------------------------------------ |
| `web-rail.gts`           | The page: the shell, the two layouts, and the current app and view |
| `web-rail/app-rail.gts`  | `AppRail`: the icon links of the apps, with tooltips               |
| `web-rail/view-nav.gts`  | `ViewNav`: the links to the views of one app                       |
| `web-rail/view-page.gts` | `ViewPage`: the `Page` of one view                                 |
| `web-rail/data.ts`       | The sample data: the apps, their views and the rows                |

The page keeps the current app and the current view in tracked properties, `app` and `view`.
`showApp` shows an app at its first view, and `showView` shows a view. The rail is a plain list
of links, 3.5rem wide. Joinery's Sidebar is not necessary for it.

## Phone mode

This shell uses the **tab bar and stack** mode. Below 768px the page renders no sidebar and no
header. The rail becomes a `TabBar` in the shell's footer. Each tab is a stack with two levels: the
views of the app (the second tier), then one view. A `NavigationBar` at the top shows the title and
the back button of the `NavigationStack`. It also shows the main action of the app as an icon
button.

The page reads the width with `matchMedia` on the window that it renders in. Thus the page also
works in a frame. The rows of the list, the back button and the action are 44px high.

The stack uses `@depth` and `@onBack`, and `@edgeSwipe={{false}}`. An app with routes removes
these three arguments and gives `@root`.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your app
(see [Materials](/getting-started/materials.md)). The header is then glass. The shell is fullscreen,
so the content scrolls below the header.

The sidebar region is one material (`@material={{true}}`) that holds the two tiers. Thus no tier is
a material inside a material. On a phone, the navigation bar and the tab bar are the materials.

## With the router

In an app with a router, each app is a route and each view is a route below it. Remove `app`,
`view`, `depth` and their actions. Put `{{outlet}}` in the place of `ViewPage`. Make each
link a `LinkTo`:

```gts
<Tooltip as |tip|>
  <LinkTo @route="mail" class="…" {{tip.trigger}}>
    <Icon @icon={{Mail}} class="size-5" />
    <span class="sr-only">Mail</span>
  </LinkTo>
  <tip.Content @side="right">Mail</tip.Content>
</Tooltip>

<TabBar @label="Apps" as |bar|>
  <LinkTo @route="mail" {{bar.item}}><Icon @icon={{Mail}} /><span>Mail</span></LinkTo>
</TabBar>
```

`LinkTo` sets `aria-current="page"` on the link of the current route. It also sets the `active`
class, and the tab bar shows that link as the current item.

## Accessibility

- The shell has one `<main>` and one `<h1>`. The heading is the title of the `Page`, or the title of
  the navigation bar on a phone.
- The sidebar region is one navigation landmark with the name `Main`. It holds two lists with
  names: `Apps`, and the name of the current app.
- The first element is the link `Skip to main content`.
- Each link of the rail has its name as hidden text. A tooltip shows the name on hover and
  on focus. The link of the current app and the link of the current view have
  `aria-current="page"`.
- The action button of the phone layout has an `aria-label`.
- The content is the region that scrolls. It is in the tab order, and the arrow keys scroll it.
- The number at the end of each view link uses the main text colour. Muted text on the
  selected link does not have the contrast that WCAG AA requires.

## Testing

The test of the shell uses `AppShellHarness` as a page object. The children of the page object are
`PageHarness`, `TabBarHarness`, `NavigationStackHarness` and `NavigationBarHarness`. The test also
uses `TooltipHarness`, `ItemHarness` and `EmptyHarness`. See the Test tab.
