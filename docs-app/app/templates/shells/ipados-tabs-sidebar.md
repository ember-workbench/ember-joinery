# Tablet tab bar and sidebar

A tablet app frame with a tab bar at the top that the user can change into a sidebar.

<Example @name="ipados-tabs-sidebar" @title="ipados-tabs-sidebar" @block={{true}} @blockHeight={{800}} />

A fullscreen [App Shell](/components/app-shell.md) holds a floating
[Tab Bar](/components/tab-bar.md) at the top, in the centre. A button is beside the tab bar. The
button replaces the tab bar with a [Sidebar](/components/sidebar.md). The sidebar lists the same
sections and, below a group label, the collections. A button in the sidebar goes back to the tab
bar.

The content is a [Page](/components/page.md) in a
[Navigation Stack](/components/navigation-stack.md). The stack shows a list of recipes, then one
recipe with a back button. A section that has no recipes shows an [Empty](/components/empty.md)
state. The shell has the structure of a tablet app, with Joinery's theme and the icons of lucide.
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

| File                                      | What it is                                                         |
| ----------------------------------------- | ------------------------------------------------------------------ |
| `ipados-tabs-sidebar.gts`                 | The page: the stack, the shell, the `Page`, and the current screen |
| `ipados-tabs-sidebar/section-tabs.gts`    | `SectionTabs`: the tab bar, at the top or at the bottom            |
| `ipados-tabs-sidebar/section-sidebar.gts` | `SectionSidebar`: the sections, the collections, and the button    |
| `ipados-tabs-sidebar/recipe-list.gts`     | `RecipeList`: the first screen of a section, or the empty state    |
| `ipados-tabs-sidebar/recipe-detail.gts`   | `RecipeDetail`: the second screen, one recipe                      |
| `ipados-tabs-sidebar/data.ts`             | The sample data: the sections, the collections and the recipes     |

The page keeps four tracked properties. Two are the screen and the open recipe. The other two are
the user's choice of navigation (`sidebar`) and whether the window is a phone's (`isPhone`). An app
can keep `sidebar` in storage.

The sidebar's provider has `@cookieName={{false}}`, so the previews of this guide do not share
their state. Remove it in your app.

## Phone mode

This shell uses the **tab bar and stack** mode. Below 768px the tab bar is a bar at the bottom
(`@placement="bottom"`), in the shell's footer. The sidebar and its button do not show. Each section
is a stack of two screens. The second screen has a back button with the name of the section.

The title of the screen is a bar that stays at the top. The tabs, the rows and the back button are
44px high or more. The collections are in the sidebar only. An app must give a phone a way to them,
for example from the Recipes screen.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your app
(see [Materials](/getting-started/materials.md)). With the tab bar at the top, the shell's header is
clear (`@material={{false}}`). The capsule of tabs and the round button are the materials, and the
content scrolls below them.

With the sidebar, the sidebar region is the material (`@material={{true}}`). The title of the page
is then a sticky material bar. On a phone, the surface of the tab bar is the material, so the footer
is not (`@material={{false}}`). The scroll edges are `soft`.

## With the router

In an app with a router, each section is a route and a recipe is a child route. Remove
`screen`, `recipe` and `navigate`. Put `{{outlet}}` in the `Page`. Remove `@depth` and `@onBack`
from the stack. The stack then reads its depth from the router. Make each tab a `LinkTo`:

```gts
<TabBar @label="Sections" @placement={{@placement}} as |bar|>
  <LinkTo @route="recipes" {{bar.item}}>
    <Icon @icon={{BookOpen}} /><span>Recipes</span>
  </LinkTo>
</TabBar>
```

The `active` class that `LinkTo` adds shows the item as the current item. In the sidebar, use
`<LinkTo {{sidebar.menuButton isActive=…}}>`, as the [Web sidebar](/shells/web-sidebar.md)
shell does.

## Accessibility

- The shell has one `<main>` and one `<h1>`, the title of the `Page`. The first element is the
  link `Skip to main content`.
- The tab bar is a `<nav>` with the name `Sections`. Its items are links, and the current item
  has `aria-current="page"`. A collection is a part of the recipes, so the Recipes tab is then
  the current item.
- The two buttons that change the navigation have the names `Show sidebar` and
  `Show tab bar`.
- In the sidebar, the link of the current screen has `aria-current="page"`.
- The back button has the name of the section that it goes back to.
- The content is the region that scrolls. It is in the tab order, and the arrow keys scroll it.

## Testing

The test of the shell uses `AppShellHarness` as a page object. The children of the page object are
`TabBarHarness`, `SidebarHarness`, `PageHarness` and `ButtonHarness`. The test also uses
`NavigationStackHarness` for the stack. See the Test tab. The test covers the tab bar, the change to
the sidebar and back, and the stack. It also covers the phone layout at 375px, the right-to-left
layout and the materials.
