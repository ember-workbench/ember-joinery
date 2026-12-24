# Web aside

A web app frame with a table of records and an inspector for the record that the user picks.

<Example @name="web-aside" @title="web-aside" @block={{true}} @blockHeight={{800}} />

A `SidebarProvider` goes round an [App Shell](/components/app-shell.md) in its `alt` layout,
fullscreen. The sidebar region holds a small [Sidebar](/components/sidebar.md) with the app's
navigation. The content is an [Inspector](/components/inspector.md). Its content is a
[Page](/components/page.md) with a sticky header and a [Table](/components/table.md) of orders. Its
pane shows the properties of the selected order: a status [Select](/components/select.md), the
fields and the activity.

The page header holds the sidebar's trigger and the inspector's trigger. The other screens show an
[Empty](/components/empty.md) state. Pick 375 to see the shell on a phone. Press Glass to see the
shell as glass.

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

| File                             | What it is                                                                 |
| -------------------------------- | -------------------------------------------------------------------------- |
| `web-aside.gts`                  | The page: the provider, the shell, the inspector, the `Page` and its state |
| `web-aside/app-sidebar.gts`      | `AppSidebar`: the product name and the links to the screens                |
| `web-aside/orders-table.gts`     | `OrdersTable`: the table, with a button in each row that selects it        |
| `web-aside/order-properties.gts` | `OrderProperties`: the body of the inspector                               |
| `web-aside/data.ts`              | The sample data: the navigation, the orders, the statuses and the activity |

The page keeps the current screen, the selected order and the changed statuses in tracked
properties. `select` sets the order and opens the inspector with its `setOpen`.

The example has `@cookieName={{false}}` on the `SidebarProvider` and on the `Inspector`. Thus the
previews in the guide do not share their state. Remove it in an app. The sidebar and the
inspector then keep their state in a cookie.

## Phone mode

The inspector uses its compact mode. An inspector narrower than 640px (`@compactBreakpoint`,
measured on the inspector) shows the pane in a sheet from the bottom. The sheet is closed at the
start. A row of the table opens the sheet, and the trigger in the page header opens it too.

The app navigation uses the **drawer** mode. Below 768px the Sidebar is a sheet, and the
trigger in the page header opens it. A link in the sheet shows its screen and closes the sheet.
The table hides its Placed column. The buttons in the rows and in the page header are 44px
high.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your
app (see [Materials](/getting-started/materials.md)). This shell has no shell header: the
sticky header of the `Page` is the bar. It is a material, and the table scrolls under it. The
sidebar region and the pane of the inspector are materials too (`@material={{true}}`). The
page header avoids the top safe area (`--jn-safe-top`).

## With the router

In an app with a router, each screen is a route. Remove `screen` and `navigate`. Put `{{outlet}}` in
the `inspector.Content`. Make each link of the sidebar a `LinkTo`:

```gts
<@sidebar.MenuItem>
  <LinkTo
    @route="orders"
    {{@sidebar.menuButton isActive=(this.isActive "orders")}}
    {{on "click" (fn @sidebar.setOpenMobile false)}}
  >
    <Icon @icon={{ShoppingCart}} />
    <span>Orders</span>
  </LinkTo>
</@sidebar.MenuItem>
```

`router` is the router service, and `isActive` calls `router.isActive`. `LinkTo` sets
`aria-current="page"` on the link of the current route. Keep the selected order in a query
parameter, so a link can open an order.

## Accessibility

- The shell has one `<main>` and one `<h1>` (the title of the `Page`). The title of the pane
  is an `<h2>`.
- The sidebar region is a navigation landmark with the name `Main`. The pane is an `<aside>`
  with the name `Order details`. In the phone layout it is a modal dialog with the same name.
- The first element is the link `Skip to main content`.
- The link of the current screen has `aria-current="page"`. The button of the selected row has
  `aria-pressed="true"`.
- The inspector's trigger has a name (`Toggle the details`) and `aria-expanded`.
- The status Select takes its name from the text `Status` (`aria-labelledby`).
- The text in the pane uses the main text colour. Muted text on the sidebar surface does not
  always have the contrast that WCAG AA requires.
- The Sidebar's `@side` is a physical side. The page reads the text direction
  ([Direction](/primitives/direction.md)). Where the text runs right to left, the page puts the
  sidebar on the right. The inspector is then on the left.

## Testing

The test of the shell uses `SidebarHarness` as a page object. The children of the page object are
`AppShellHarness`, `InspectorHarness`, `PageHarness`, `TableHarness` and `SelectHarness`. The test
also uses `EmptyHarness`. See the Test tab.
