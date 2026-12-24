# Web header and sidebar

A web app frame with the header across the top, the sidebar below it, and an aside for details.

<Example @name="web-header-sidebar" @title="web-header-sidebar" @block={{true}} @blockHeight={{800}} />

A `SidebarProvider` goes round an [App Shell](/components/app-shell.md) in its default layout, so
the header runs over the sidebar. The header holds the sidebar's trigger, the product name and a
global search [Input](/components/input.md) in the centre. It also holds a user menu (an
[Avatar](/components/avatar.md) in a [Dropdown Menu](/components/dropdown-menu.md)). The
[Sidebar](/components/sidebar.md) starts below the header and slides off the screen. The content is
a [Page](/components/page.md) with a [Table](/components/table.md) of invoices or an
[Empty](/components/empty.md) state. On a screen of 1280px or more, an aside shows the details of
the selected invoice.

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

| File                                     | What it is                                                                |
| ---------------------------------------- | ------------------------------------------------------------------------- |
| `web-header-sidebar.gts`                 | The page: the provider, the shell, the `Page`, the aside, and its state   |
| `web-header-sidebar/site-header.gts`     | `SiteHeader`: the trigger, the product name, the search and the user menu |
| `web-header-sidebar/app-sidebar.gts`     | `AppSidebar`: two groups of links                                         |
| `web-header-sidebar/invoices-screen.gts` | `InvoicesScreen`: the table, with a button in each row that selects it    |
| `web-header-sidebar/invoice-details.gts` | `InvoiceDetails`: the content of the aside                                |
| `web-header-sidebar/empty-screen.gts`    | `EmptyScreen`: the empty state of a screen that has no content            |
| `web-header-sidebar/data.ts`             | The sample data: the navigation, the screens and the invoices             |

The page keeps three values in tracked properties: the current screen, the search text
and the selected invoice. The search filters the table.

## Phone mode

This shell uses the **drawer** mode. Below 768px the Sidebar is a sheet, and the trigger in the
header opens it. A link in the sheet shows its screen and closes the sheet.

A search button replaces the search field. It shows the field in the place of the product name, and
a second press hides it. The aside does not show below 1280px. Put nothing in the aside that the
user cannot reach from the content. The controls in the header and the links in the sheet are 44px
high.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your
app (see [Materials](/getting-started/materials.md)). The header is then glass. The shell is
fullscreen, so the content scrolls below the header. The sidebar region and the aside are
materials too (`@material={{true}}`), so the Sidebar draws no background of its own.

## With the router

In an app with a router, each screen is a route. Remove `screen` and `navigate`. Put `{{outlet}}` in
the `Page`. Make each link a `LinkTo`:

```gts
isActive = (route: string) => this.router.isActive(route)

<@sidebar.MenuItem>
  <LinkTo
    @route="invoices"
    {{@sidebar.menuButton isActive=(this.isActive "invoices")}}
    {{on "click" (fn @sidebar.setOpenMobile false)}}
  >
    <Icon @icon={{Receipt}} />
    <span>Invoices</span>
  </LinkTo>
</@sidebar.MenuItem>
```

`router` is the router service. `LinkTo` sets `aria-current="page"` on the link of the
current route. Render the aside from the route that has details to show.

## Accessibility

- The shell has one `<main>` and one `<h1>` (the title of the `Page`). The sidebar region is a
  navigation landmark with the name `Main`. The aside is a landmark with the name
  `Invoice details`.
- The first element is the link `Skip to main content`.
- The link of the current screen has `aria-current="page"`.
- The search field has the name `Search`. On a phone, the button that replaces it has
  `aria-expanded`. Its name changes to `Close search` while the field shows.
- The button of the selected invoice has `aria-pressed="true"`.
- The content is the region that scrolls. It is in the tab order, and the arrow keys scroll it.
- The Sidebar's `@side` is a physical side. The page reads the text direction
  ([Direction](/primitives/direction.md)). Where the text runs right to left, the page puts the
  sidebar on the right.
- The initials in the avatar use `bg-primary` and `text-primary-foreground`. They then have
  the contrast that WCAG AA requires. The default colours of the Avatar fallback do not have this
  contrast.

## Testing

The test of the shell uses `SidebarHarness` as a page object. The children of the page object are
`AppShellHarness`, `PageHarness`, `InputHarness` and `DropdownMenuHarness`. The test also uses
`TableHarness` and `EmptyHarness`. See the Test tab.
