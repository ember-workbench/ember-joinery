# Web list and detail

A web app frame with a list of records and the detail of the record that the user picks.

<Example @name="web-list-detail" @title="web-list-detail" @block={{true}} @blockHeight={{800}} />

A `SidebarProvider` goes round an [App Shell](/components/app-shell.md) in its `alt` layout,
fullscreen. The sidebar region holds a small [Sidebar](/components/sidebar.md) with the app's
navigation. The header holds the sidebar's trigger and the title of the screen. The content is a
[Split View](/components/split-view.md) of two columns.

The first column is a list of contacts with a search [Input](/components/input.md). The second
column is a [Page](/components/page.md) for the selected contact, with its actions. The line between
the columns moves. The other screens show an [Empty](/components/empty.md) state. Pick 375 to see
the shell on a phone. Press Glass to see the shell as glass.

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

| File                                 | What it is                                                      |
| ------------------------------------ | --------------------------------------------------------------- |
| `web-list-detail.gts`                | The page: the provider, the shell, the split view and its state |
| `web-list-detail/app-sidebar.gts`    | `AppSidebar`: the product name and the links to the screens     |
| `web-list-detail/contact-list.gts`   | `ContactList`: the search field and one link for each contact   |
| `web-list-detail/contact-detail.gts` | `ContactDetail`: the `Page` of one contact                      |
| `web-list-detail/data.ts`            | The sample data: the navigation, the contacts and the activity  |

The page keeps the current screen, the search text and the selected contact in tracked
properties. `select` sets the contact and calls the split view's `showColumn`.

The example has `@cookieName={{false}}` on the `SidebarProvider` and on the `SplitView`. Thus the
previews in the guide do not share their state. Remove it in an app. The sidebar and the split
view then keep their state in a cookie.

## Phone mode

The list and the detail use the **stack** of the `SplitView`. A view narrower than 640px
(`@compactBreakpoint`, measured on the view) shows one column at a time. The list is the first
screen. A contact shows the detail, and the split view's `BackButton` in the page header
returns to the list. `BackButton` renders only in a compact view, and `SidebarToggle` only in a
wide view. Thus one template serves the two layouts.

The app navigation uses the **drawer** mode. Below 768px the Sidebar is a sheet, and the
trigger in the header opens it. A link in the sheet shows its screen and closes the sheet. The
rows of the list and the controls in the headers are 44px high or more.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your
app (see [Materials](/getting-started/materials.md)). The header is then glass, and the sidebar
region is a material too (`@material={{true}}`). The two columns scroll by themselves, below
the header: a split view gives each column its own scroll container.

## With the router

In an app with a router, the list is a route and each contact is a route below it. Remove
`selected` and `select`. Put `{{outlet}}` in the `Detail`. Make each row a `LinkTo`:

```gts
<view.Sidebar @label="Contacts">
  {{#each @model as |contact|}}
    <LinkTo
      @route="contacts.contact"
      @model={{contact.id}}
      {{on "click" (fn view.showColumn "detail")}}
    >{{contact.name}}</LinkTo>
  {{/each}}
</view.Sidebar>
<view.Detail @label="Contact">{{outlet}}</view.Detail>
```

`LinkTo` sets `aria-current="page"` on the link of the current contact. For the app
navigation, see [Web sidebar](/shells/web-sidebar.md).

## Accessibility

- The shell has one `<main>` and one `<h1>`: the title of the screen, in the header. The name
  of the contact is an `<h2>` (`<page.Title @as="h2">`), so each screen of the phone layout
  has the `<h1>`.
- The sidebar region is a navigation landmark with the name `Main`. Each column of the split
  view is a region with a name: `Contacts` and `Contact`.
- The first element is the link `Skip to main content`.
- The link of the current screen and the link of the current contact have
  `aria-current="page"`.
- The line between the columns is a separator that the arrow keys, `Home` and `End` move.
- The second line of each row uses the main text colour. Muted text on the selected row does
  not have the contrast that WCAG AA requires.
- The Sidebar's `@side` is a physical side. The page reads the text direction
  ([Direction](/primitives/direction.md)). Where the text runs right to left, the page puts the
  sidebar on the right.

## Testing

The test of the shell uses `SidebarHarness` as a page object. The children of the page object are
`AppShellHarness`, `SplitViewHarness`, `PageHarness` and `InputHarness`. The test also uses
`EmptyHarness`. See the Test tab.
