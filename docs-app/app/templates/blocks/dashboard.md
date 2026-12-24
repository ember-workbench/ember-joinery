# Dashboard

A dashboard with sidebar, charts and data table.

<Example @name="dashboard-01" @title="dashboard-01" @block={{true}} @blockHeight={{1000}} />

The block has an inset [Sidebar](/components/sidebar.md) that slides off the screen, and a header
with its trigger. It also has four section cards, an interactive area [Chart](/components/chart.md)
and a [Data Table](/components/data-table.md) of a document's sections. You can select the rows,
page through them, hide columns and drag rows into a new order. Each row opens a
[Drawer](/components/drawer.md) with its chart and form. Pick 375 to see the block on a phone, with
the sidebar in a sheet. The [live demo](https://ember-workbench.dev/joinery/demo/) is this block, as
an app copies it in.

## Installation

Blocks are not in a package. Copy the block's files into your app. Its Template tab shows every
file, and Copy takes them all. The block uses
`@ember-joinery/ember`, the chart and data table add-ons, and lucide's icons:

```bash
pnpm add @ember-joinery/ember @ember-joinery/chart @ember-joinery/data-table lucide
```

It also uses Tailwind's utilities for its layout (`@container/main`, `@xl/main:grid-cols-2`…), as
upstream's does. See [Installation](/getting-started/installation.md) for a Tailwind app.

## Files

| File                                      | What it is                                                                                   |
| ----------------------------------------- | -------------------------------------------------------------------------------------------- |
| `dashboard-01.gts`                        | The page: a `SidebarProvider` with `--sidebar-width` and `--header-height`, and its inset    |
| `dashboard-01/app-sidebar.gts`            | `AppSidebar`: the sidebar's header, navigation, documents, secondary links and user          |
| `dashboard-01/nav-main.gts`               | `NavMain`: Quick Create, the inbox, and the main navigation                                  |
| `dashboard-01/nav-documents.gts`          | `NavDocuments`: the documents, each with a menu of actions                                   |
| `dashboard-01/nav-secondary.gts`          | `NavSecondary`: Settings, Get Help and Search, at the sidebar's foot                         |
| `dashboard-01/nav-user.gts`               | `NavUser`: the user's menu                                                                   |
| `dashboard-01/site-header.gts`            | `SiteHeader`: the trigger and the page's title                                               |
| `dashboard-01/section-cards.gts`          | `SectionCards`: four [Cards](/components/card.md) with a trend [Badge](/components/badge.md) |
| `dashboard-01/chart-area-interactive.gts` | `ChartAreaInteractive`: stacked areas over 3 months, 30 or 7 days                            |
| `dashboard-01/data-table.gts`             | `DataTable`: the sections' table, its views and its pagination                               |
| `dashboard-01/sortable.ts`                | `SortableRows`: the rows' drag and drop, which upstream takes from dnd-kit                   |
| `dashboard-01/data.ts`                    | The sections: upstream's `data.json`                                                         |

The sidebar's parts take the `SidebarProvider`'s yield (`@sidebar`), where upstream's parts call
`useSidebar()`. The chart and each row's drawer are deeper in the page. They read `isMobile`
through [`<UseSidebar>`](/components/sidebar.md#usesidebar), where upstream's call
`useIsMobile()`. Both use the same 768px breakpoint, which they measure in the window that the
block renders in.

## Where it parts from upstream

- **Drag and drop.** Upstream's table reorders its rows with dnd-kit. Joinery has no drag-and-drop
  package, so the block has its own `SortableRows`. The handle drags its row only up and down. A
  mouse, a pen or a finger can drag it (upstream's mouse and touch sensors). The other rows make
  room, and a drop reorders the data (dnd-kit's `closestCenter`, `restrictToVerticalAxis` and
  `verticalListSortingStrategy`). The handle has `touch-action: none` and keeps the pointer while it
  drags. Thus, a touch on the handle drags the row and does not scroll the page. From the keyboard,
  Space or Enter picks a row up. The up and down arrows move it one row at a time (dnd-kit's
  sortable keyboard coordinates). dnd-kit's default moves 25px a press. Space, Enter or Tab drops
  it, and Escape puts it back. Left and right move nothing, as in upstream's block. Upstream's
  coordinates find no row beside a row in a column, so text direction does not change them.
  dnd-kit's instructions describe the handle, and a live region says each step in dnd-kit's words.
  Upstream's dnd-kit also scrolls the page when you drag a row near its edge. `SortableRows` does
  not.
- **The row's type.** Upstream infers the type from a zod schema. Joinery does not use zod, so
  the type is an interface (`Section`, in `data.ts`).
- **Headers.** Upstream's drag column has an empty header, and its actions column has no header.
  A header cell needs a name, so each column has a visually hidden name ("Reorder", "Actions").
- **Add Section.** Below the `lg` breakpoint, upstream's button shows only its icon, with no
  name. Joinery's button has `aria-label="Add Section"` at every width.
- **Focus in the drawer.** Its scrolling region takes focus, so the keyboard can scroll it.
- `DataTable` from `@ember-joinery/data-table` goes around upstream's Tabs, as
  `display: contents`. Thus, `DataTableHarness` can find each part (`dt.head`, `dt.row`,
  `dt.viewOptions`…), and the header cells carry `aria-sort`.
- **The section cards' titles** add `leading-8 @[250px]/card:leading-9`. Upstream's
  `CardTitle` runs its classes through tailwind-merge. There, `text-2xl` and
  `@[250px]/card:text-3xl` drop the Card title's own `leading-snug`. Thus, the title takes their
  line heights (2rem, then 2.25rem). Joinery merges no classes, so its Card title keeps
  `leading-snug`. Tailwind's `text-*` utilities read it before their own line height. Without
  these classes, the titles are about 5px taller than upstream's, and everything below them
  moves with them. An app that copies the block keeps them for the same reason. The same applies
  to any `text-*` class on a Joinery part whose style sets its leading.
- **The user's avatar.** Upstream's `data.user.avatar` is `/avatars/shadcn.jpg`, an image from
  ui.shadcn.com's own `public/` folder. The block keeps the path, but the guide and the live demo do
  not serve that image. The parity reference app also does not serve it, so both sides of the parity
  check are the same. Thus, the request fails, and the avatar shows its fallback, "CN". On
  ui.shadcn.com, the avatar shows a photo. An app that copies the block gives `data.user` its own
  user's name, email and picture.
- **The chart's range on a phone.** Upstream's effect switches the chart to the last 7 days each
  time the window becomes a phone's width. Joinery's block does this when the Sidebar's provider
  reports a window narrower than 768px (its `isMobile`, read through `<UseSidebar>`). It acts in the
  microtask after the render that saw the change. Thus, it runs after its render, as an effect does.

Pixel for pixel, the block is upstream's. Its parity check compares the whole page, sidebar,
cards, chart and table, in light and dark (`parity/map/blocks.json`).

## Accessibility

- The sidebar, its trigger and its mobile sheet are the [Sidebar](/components/sidebar.md)'s.
  See its Accessibility notes.
- The table's checkboxes have names ("Select all", "Select row"). A visually hidden label names
  each Target, Limit and unassigned Reviewer. Visually hidden text names the icon buttons
  ("Open menu", "Go to next page"…).
- In two places, upstream's colours do not meet WCAG AA's 4.5:1 for small text. The first is the
  avatar's initials (see [Avatar](/components/avatar.md)). The second is a selected row's muted
  text, in its type badge and an unassigned reviewer's placeholder. That text is
  `--muted-foreground` on the row's `--muted` tint. Joinery keeps these colours. To meet AA, darken
  the muted text in a selected row:

  ```css
  tr[data-state='selected'] .text-muted-foreground {
    color: var(--foreground);
  }
  ```

## Testing

The block's test drives it with `SidebarHarness`, `CardHarness`, `ChartHarness`,
`ToggleGroupHarness`, `TabsHarness`, `DataTableHarness`, `SelectHarness`,
`DropdownMenuHarness`, `DrawerHarness` and `ToasterHarness`. The table is a page object (see its
Test tab). The test covers the chart's ranges, row selection and paging, a hidden column, and the
views' tabs and select. It drags a row with the keyboard, a mouse and a finger. It also covers a
row's drawer, and the toast that its target's form shows when it saves.

The test also shows the block in the guide's frame at 375px, as on a phone. The sidebar is in a
sheet, and the chart shows the last 7 days. A row's drawer comes from the bottom of the screen,
without its chart.

## Upstream

shadcn/ui's [`dashboard-01`](https://ui.shadcn.com/blocks) block, from
`apps/v4/registry/bases/radix/blocks/dashboard-01` at shadcn-ui/ui@8ab2771, in the Nova style.
Each of its `IconPlaceholder`s is the lucide icon it names.
