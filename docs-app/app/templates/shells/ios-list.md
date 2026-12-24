# iOS list

A phone app with one plain list: pull to refresh, sections, and the actions of a row in menus.

<Example @name="ios-list" @title="ios-list" @block={{true}} @blockHeight={{760}} />

The shell is an [App Shell](/components/app-shell.md) in its fullscreen mode. Its content is a
[Pull to Refresh](/components/pull-to-refresh.md) round a
[Navigation Bar](/components/navigation-bar.md) with a large title and the list. The list has
sections with headers that stick below the bar. Each row is an [Item](/components/item.md) in a
[Context Menu](/components/context-menu.md). Its More button opens a
[Dropdown Menu](/components/dropdown-menu.md) of the same actions. A list with no rows shows an
[Empty](/components/empty.md) state.

Pick 375 to see the shell on a phone. Press Glass to see the shell as glass.

## Installation

No package exports the shells. Copy the files of the shell into your app. The Template tab shows
each file. The Copy button copies all the files. The shell uses `@ember-joinery/ember`,
`@ember-joinery/primitives` and the icons of lucide:

```bash
pnpm add @ember-joinery/ember @ember-joinery/primitives lucide
```

The shell uses Tailwind utilities for its layout. See
[Installation](/getting-started/installation.md) for a Tailwind app.

The shell avoids the safe areas of the device (`--jn-safe-top` and the others). These values are 0
until the page covers the full screen. To make the page cover the full screen, add
`viewport-fit=cover` to the viewport `<meta>` of your app. That is the work of the app, not of the
shell.

## Files

| File                          | What it is                                                      |
| ----------------------------- | --------------------------------------------------------------- |
| `ios-list.gts`                | The page: the shell, the pull to refresh, the bar, and the rows |
| `ios-list/notice-section.gts` | A section: a header that sticks, and its rows                   |
| `ios-list/notice-row.gts`     | A row, with its two menus                                       |
| `ios-list/all-clear.gts`      | The empty state, with a Refresh button                          |
| `ios-list/data.ts`            | The sample data: the sections, and what a refresh brings        |

The page keeps the sections in a tracked property. `reload` is the `@onRefresh` of the pull to
refresh. It returns a promise, and the indicator turns until the promise settles. Replace its
timer with the request of your app.

The shell's `<main>` scrolls, not the root of the pull to refresh. Thus the page gives the `<main>`
as `@scrollElement`. The bar is over the top of the list. Thus a class on the pull to
refresh moves its indicator below the bar. The headers of the sections stick at the same
offset, 2.75rem, the height of the bar.

A row has no swipe actions. A swipe has no keyboard or pointer equivalent that a user can find. Thus
the actions are in two menus of the same items.

## Phone mode

The shell is the phone mode: it has one layout, the layout of a phone. On a window wider than 30rem,
the same layout is a centred column 30rem wide. The column has a border at each side.

A pull down from the top of the list refreshes it, with a touch or a pen. The Refresh button in the
bar does the same for each user. The More button of a row is 44px, and so are the buttons of the
bar. A long press on a row opens the same menu as the More button.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your
app (see [Materials](/getting-started/materials.md)). The navigation bar is a material. The shell is
fullscreen, so the list scrolls under the bar. The bar is clear while the large title shows, where
the browser has scroll-driven animations. The headers of the sections are content: they stay opaque,
and they stick below the bar.

## With the router

This shell has one screen, so it has no navigation of its own. In an app with a router, put the
shell in the template of a route. Load the list in the route:

```gts
// app/templates/notifications.gts
<PullToRefresh @onRefresh={{this.refresh}} @scrollElement={{this.main}} as |pull|>
  …
</PullToRefresh>
```

```ts
// In the component: load the model of the route again.
refresh = () => this.router.refresh('notifications')
```

To push a screen from a row, add a [Navigation Stack](/components/navigation-stack.md) with
`@root="notifications"` round the bar and the `{{outlet}}`. Then make the row a `LinkTo`, as
[iOS stack](/shells/ios-stack.md) does.

## Accessibility

- The shell has one `<main>` and one `<h1>`: the `Title` of the navigation bar. The large title
  is a visual copy, with `aria-hidden`.
- The first element is the link `Skip to main content`.
- The `<main>` scrolls, so it is in the tab order and the arrow keys scroll it.
- Each section is a region with the text of its header as its name. The header is an `<h2>`.
- A pull is a touch gesture. The Refresh button in the bar does the same with a keyboard or a mouse.
  The Refresh button in the empty state also does this. The button is disabled during a refresh.
- The pull to refresh has a live region: it says `Refreshing`, and then `Updated`.
- The More button of a row has the name `More actions:` and the title of the row. The menu of
  a right click or a long press has the same items.
- An unread row has a dot, and the text `Unread` for assistive technology.

## Testing

The test of the shell uses `AppShellHarness` as a page object. The children of the page object are
`NavigationBarHarness` and `PullToRefreshHarness`. A row is an `ItemHarness` with a
`DropdownMenuHarness` and a `ContextMenuHarness`. The test also uses `ButtonHarness` and
`EmptyHarness`. See the Test tab.
