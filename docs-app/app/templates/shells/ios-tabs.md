# iOS tabs

A phone app with a tab bar: four tabs and a search, each with a stack of its own.

<Example @name="ios-tabs" @title="ios-tabs" @block={{true}} @blockHeight={{760}} />

The shell is an [App Shell](/components/app-shell.md) in its fullscreen mode. Its footer holds a
floating [Tab Bar](/components/tab-bar.md) with four items, a search item and an accessory (a mini
player). Its content is a [Navigation Stack](/components/navigation-stack.md) with a
[Navigation Bar](/components/navigation-bar.md) that has a large title. Each row is an
[Item](/components/item.md), and the search screen has an [Input](/components/input.md). Pick 375 to
see the shell on a phone. Press Glass to see the shell as glass.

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

| File                         | What it is                                                              |
| ---------------------------- | ----------------------------------------------------------------------- |
| `ios-tabs.gts`               | The page: the shell, the stack, the tab bar, and the section that shows |
| `ios-tabs/entry-list.gts`    | The first screen of a tab: a row for each entry                         |
| `ios-tabs/entry-detail.gts`  | The second screen of a tab: one entry and its tracks                    |
| `ios-tabs/search-screen.gts` | The first screen of the search: a field and the results                 |
| `ios-tabs/mini-player.gts`   | The content of the accessory: the track and a play button               |
| `ios-tabs/data.ts`           | The sample data: the tabs, their entries, and the search                |

The page keeps the current section in `section`, and the entry that each section shows in
`opened`. Thus each tab has its own stack. A tab shows the screen that it had when the user
left it. A press on the current tab goes back to its first screen.

The shell sets `--app-shell-footer-height` to `4rem`, the height of a floating tab bar. The
footer has `@material={{false}}` and `@scrollEdge="none"`, because the capsule of the tab bar is
the material. The tab bar is not in the element that scrolls. Thus the page gives it the shell's
`<main>` as `@scrollElement`. A scroll down then makes the bar small (`@minimizeOnScroll`).

The accessory is over the content and takes no room. The content has `pb-14` for it.

## Phone mode

The shell is the phone mode: it has one layout, the layout of a phone. On a window wider than 30rem,
the same layout is a centred column 30rem wide. The column has a border at each side.

This is the **tab bar and stack** mode. The tab bar shows the top-level sections. One screen shows
at a time, with a back button on the second level. Each item of the tab bar is 44px or more in each
direction. So are the rows and the back button.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your
app (see [Materials](/getting-started/materials.md)). The capsule of the tab bar, its search item
and its accessory are materials. The navigation bar is a material too. The shell is fullscreen, so
the content scrolls under all of them. The footer of the shell is not a material, so no material is
in a material.

## With the router

In an app with a router, each tab is a route with nested routes for its stack. Give the stack
the route of the current tab as `@root`. Make each item a `LinkTo` with the `item` modifier:

```gts
<NavigationStack @root={{this.tabRoute}} as |stack|>
  <NavigationBar @largeTitle={{this.isFirstScreen}} as |bar|>
    <bar.Leading><stack.BackButton class="h-11" /></bar.Leading>
    <bar.Title>{{this.title}}</bar.Title>
  </NavigationBar>
  {{outlet}}
</NavigationStack>

<TabBar @variant="floating" @minimizeOnScroll={{true}} @scrollElement={{this.main}} as |bar|>
  <LinkTo @route="listen" {{bar.item}}><Icon @icon={{Headphones}} /><span>Listen</span></LinkTo>
  <LinkTo @route="library" {{bar.item}}><Icon @icon={{LibraryBig}} /><span>Library</span></LinkTo>
  <bar.Search @href="/search" @current={{this.isSearch}} />
</TabBar>
```

`tabRoute` is the first segment of the current route name (`listen` for `listen.mix`). `LinkTo`
adds the `active` class to the link of the current route. The tab bar shows that item as
the current item. `Search` has no modifier form: give it `@href` and `@current`. A link to a
tab goes to the first screen of that tab.

## Accessibility

- The shell has one `<main>` and one `<h1>`: the `Title` of the navigation bar. The large title
  is a visual copy, with `aria-hidden`.
- The first element is the link `Skip to main content`.
- The `<main>` scrolls, so it is in the tab order and the arrow keys scroll it.
- After a push or a pop, the content starts at its top and focus goes to the `<main>`. The
  control that had focus is not there after the change.
- The tab bar is a navigation landmark with the name `Tabs`. It is a list of links, not a
  `tablist`: the current item has `aria-current="page"`.
- The search item has the name `Search`, and the field of the search screen has the name
  `Search music`.
- The button of the mini player has the name `Pause` or `Play`.
- When the bar is small, its labels do not show, but assistive technology reads them.

## Testing

The test of the shell uses `AppShellHarness` as a page object. The children of the page object are
`TabBarHarness`, `NavigationStackHarness` and `NavigationBarHarness`. The test also uses
`ItemHarness`, `InputHarness` and `ButtonHarness`. See the Test tab.
