# Web sidebar

A web app frame with a full-height sidebar and a header beside it.

<Example @name="web-sidebar" @title="web-sidebar" @block={{true}} @blockHeight={{800}} />

A `SidebarProvider` goes round an [App Shell](/components/app-shell.md) in its `alt` layout. The
shell's sidebar region holds a [Sidebar](/components/sidebar.md) that collapses to its icons. The
Sidebar has a workspace switcher (a [Dropdown Menu](/components/dropdown-menu.md)) and two groups of
links. It also has one [Collapsible](/components/collapsible.md) sub-menu, a user menu with an
[Avatar](/components/avatar.md), and a rail.

The header holds the sidebar's trigger and a [Breadcrumb](/components/breadcrumb.md). It also holds
a search button that opens a [Command](/components/command.md) dialog, and a notifications button.
The content is a [Page](/components/page.md) that changes with the navigation:
[Cards](/components/card.md), a [Table](/components/table.md), or an [Empty](/components/empty.md)
state. Pick 375 to see the shell on a phone. Press Glass to see the shell as glass.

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

| File                               | What it is                                                                     |
| ---------------------------------- | ------------------------------------------------------------------------------ |
| `web-sidebar.gts`                  | The page: the provider, the shell, the `Page`, and the current screen          |
| `web-sidebar/app-sidebar.gts`      | `AppSidebar`: the workspace switcher, the navigation, the user menu, the rail  |
| `web-sidebar/site-header.gts`      | `SiteHeader`: the trigger, the breadcrumb, the search and the notifications    |
| `web-sidebar/overview-screen.gts`  | The Overview screen: four stat cards and a schedule                            |
| `web-sidebar/shipments-screen.gts` | The Shipments screen: a table                                                  |
| `web-sidebar/empty-screen.gts`     | `EmptyScreen`: the empty state of a screen that has no content                 |
| `web-sidebar/data.ts`              | The sample data: the workspaces, the navigation, the screens and the shipments |

The page keeps the current screen in a tracked property, `screen`. Each link calls `navigate`
with the id of its screen.

## Phone mode

This shell uses the **drawer** mode. Below 768px the Sidebar is a sheet, and the trigger in the
header opens it. A link in the sheet shows its screen and closes the sheet. The breadcrumb
shows the current screen only, and the search button shows its icon only. The controls in the
header and the links in the sheet are 44px high.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your
app (see [Materials](/getting-started/materials.md)). The header is then glass. The shell is
fullscreen, so the content scrolls below the header. The sidebar region is a material too
(`@material={{true}}`), so the Sidebar inside it draws no background of its own.

## With the router

In an app with a router, each screen is a route. Remove `screen` and `navigate`. Put `{{outlet}}` in
the `Page`. Make each link a `LinkTo`:

```gts
isActive = (route: string) => this.router.isActive(route)

<@sidebar.MenuItem>
  <LinkTo
    @route="shipments"
    {{@sidebar.menuButton isActive=(this.isActive "shipments")}}
    {{on "click" (fn @sidebar.setOpenMobile false)}}
  >
    <Icon @icon={{Truck}} />
    <span>Shipments</span>
  </LinkTo>
</@sidebar.MenuItem>
```

`router` is the router service. `LinkTo` sets `aria-current="page"` on the link of the
current route.

## Accessibility

- The shell has one `<main>` and one `<h1>` (the title of the `Page`). The sidebar region is a
  navigation landmark with the name `Main`. The breadcrumb is a second one with its own name.
- The first element is the link `Skip to main content`.
- The link of the current screen has `aria-current="page"`.
- The search button and the notifications button have an `aria-label`. `⌘K` (`Ctrl+K`) opens
  the search from each place in the app.
- The content is the region that scrolls. It is in the tab order, and the arrow keys scroll it.
- The Sidebar's `@side` is a physical side. The page reads the text direction
  ([Direction](/primitives/direction.md)). Where the text runs right to left, the page puts the
  sidebar on the right.
- The initials in the avatar use `bg-primary` and `text-primary-foreground`. They then have
  the contrast that WCAG AA requires. The default colours of the Avatar fallback do not have this
  contrast.

## Testing

The test of the shell uses `SidebarHarness` as a page object. The children of the page object are
`AppShellHarness`, `PageHarness`, `BreadcrumbHarness` and `CommandDialogHarness`. The test also uses
`DropdownMenuHarness`, `CardHarness`, `TableHarness` and `EmptyHarness`. See the Test tab.
