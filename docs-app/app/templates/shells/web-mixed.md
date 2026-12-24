# Web mixed navigation

A web app frame with the sections in the header and the pages of a section in the sidebar.

<Example @name="web-mixed" @title="web-mixed" @block={{true}} @blockHeight={{800}} />

The shell is a fullscreen [App Shell](/components/app-shell.md) in its default layout. The header
holds the product name and the level-1 sections as links. It also holds a user menu (an
[Avatar](/components/avatar.md) in a [Dropdown Menu](/components/dropdown-menu.md)). The sidebar
region holds the level-2 pages of the current section, and it changes when the section changes. The
content is a [Page](/components/page.md) with a [Table](/components/table.md) or an
[Empty](/components/empty.md) state. On a phone, a [Tab Bar](/components/tab-bar.md), a
[Navigation Stack](/components/navigation-stack.md) and a
[Navigation Bar](/components/navigation-bar.md) replace the header and the sidebar.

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

## Files

| File                         | What it is                                                             |
| ---------------------------- | ---------------------------------------------------------------------- |
| `web-mixed.gts`              | The page: the shell, the two layouts, and the current section and page |
| `web-mixed/site-header.gts`  | `SiteHeader`: the product name, the sections and the user menu         |
| `web-mixed/section-nav.gts`  | `SectionNav`: the links to the pages of one section                    |
| `web-mixed/section-page.gts` | `SectionPage`: the `Page` of one level-2 page                          |
| `web-mixed/user-menu.gts`    | The user menu: an avatar button and its menu                           |
| `web-mixed/data.ts`          | The sample data: the sections, their pages and the rows                |

The page keeps the current section and the current page in tracked properties, `section` and
`page`. `showSection` shows a section at its first page, and `showPage` shows a page.

## Phone mode

This shell uses the **tab bar and stack** mode. Below 768px the page renders no header and no
sidebar. A `TabBar` in the shell's footer holds the four sections. Each tab is a stack with two
levels: the list of the pages of the section, then one page. A `NavigationBar` at the top shows the
title, the back button of the `NavigationStack` and the user menu.

The page reads the width with `matchMedia` on the window that it renders in. Thus the page also
works in a frame. The rows of the list, the back button and the user menu are 44px high.

The stack uses `@depth` and `@onBack`, and `@edgeSwipe={{false}}`. An app with routes removes
these three arguments and gives `@root`.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your app
(see [Materials](/getting-started/materials.md)). The header is then glass. The shell is fullscreen,
so the content scrolls below the header. The sidebar region is a material too
(`@material={{true}}`).

On a phone, the navigation bar and the tab bar are the materials. The footer has
`@material={{false}}`, because the tab bar inside it is the material.

## With the router

In an app with a router, each section is a route and each page is a route below it. Remove
`section`, `page`, `depth` and their actions. Put `{{outlet}}` in the place of `SectionPage`. Make
each link a `LinkTo`:

```gts
<nav aria-label="Sections">
  <LinkTo @route="billing" class="…">Billing</LinkTo>
</nav>

<TabBar @label="Sections" as |bar|>
  <LinkTo @route="billing" {{bar.item}}>
    <Icon @icon={{CreditCard}} /><span>Billing</span>
  </LinkTo>
</TabBar>

<NavigationStack @root="billing" as |stack|>…</NavigationStack>
```

`LinkTo` sets `aria-current="page"` on the link of the current route. It also sets the `active`
class, and the tab bar shows that link as the current item.

## Accessibility

- The shell has one `<main>` and one `<h1>`. The heading is the title of the `Page`, or the title of
  the navigation bar on a phone.
- The sections are a navigation landmark with the name `Sections`. The sidebar region is a
  second one, with the name of the current section. On a phone the tab bar has the name
  `Sections`.
- The first element is the link `Skip to main content`.
- The link of the current section and the link of the current page have
  `aria-current="page"`.
- The user menu button has a name for assistive technology (the name of the user).
- The content is the region that scrolls. It is in the tab order, and the arrow keys scroll it.
- The initials in the avatar use `bg-primary` and `text-primary-foreground`. They then have
  the contrast that WCAG AA requires. The default colours of the Avatar fallback do not have this
  contrast.

## Testing

The test of the shell uses `AppShellHarness` as a page object. The children of the page object are
`PageHarness`, `DropdownMenuHarness`, `TabBarHarness`, `NavigationStackHarness` and
`NavigationBarHarness`. The test also uses `TableHarness` and `EmptyHarness`. See the Test tab.
