# Web stacked

A web app frame with the navigation in the header and no sidebar.

<Example @name="web-stacked" @title="web-stacked" @block={{true}} @blockHeight={{800}} />

The shell is an [App Shell](/components/app-shell.md) with a header, the content and a footer. The
header sticks to the top of the window. It holds the product name and the primary navigation. The
navigation is a row of links with the look of a [Navigation Menu](/components/navigation-menu.md)
trigger. The header also holds a user menu (an [Avatar](/components/avatar.md) in a
[Dropdown Menu](/components/dropdown-menu.md)).

The content is a [Page](/components/page.md) in a centred column, with a grid of
[Cards](/components/card.md) or an [Empty](/components/empty.md) state. A plain footer is at the end
of the content. Pick 375 to see the shell on a phone. Press Glass to see the shell as glass.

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

| File                            | What it is                                                            |
| ------------------------------- | --------------------------------------------------------------------- |
| `web-stacked.gts`               | The page: the shell, the `Page`, the footer, and the current screen   |
| `web-stacked/site-header.gts`   | `SiteHeader`: the product name, the links, the phone's menu, the user |
| `web-stacked/project-cards.gts` | The Home screen: a grid of project cards                              |
| `web-stacked/empty-screen.gts`  | `EmptyScreen`: the empty state of a screen that has no content        |
| `web-stacked/site-footer.gts`   | The content of the footer                                             |
| `web-stacked/data.ts`           | The sample data: the links, the screens and the projects              |

The page keeps the current screen in a tracked property, `screen`. Each link calls `navigate`
with the id of its screen.

The row of links is a `<nav>` of plain links, each with the classes of
`navigationMenuTriggerStyle()`. A Navigation Menu is for links that open panels. A row of
plain links does not need its keyboard pattern.

The footer is the shell's `Footer` with `@material={{false}}` and the classes `static h-auto`.
Those classes remove its sticky position and its fixed height, so it stays at the end of the
content.

## Phone mode

This shell uses the **drawer** mode. Below 768px the row of links does not show. A menu button
in the header opens a [Sheet](/components/sheet.md) with the same links. A link in the sheet
shows its screen and closes the sheet. The cards go into one column. The menu button, the user
menu and the links in the sheet are 44px high.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your
app (see [Materials](/getting-started/materials.md)). The page scrolls, and the header sticks,
so the content goes below the glass header. The footer is content, not navigation: it stays
opaque.

## With the router

In an app with a router, each screen is a route. Remove `screen` and `navigate`. Put `{{outlet}}` in
the `Page`. Make each link a `LinkTo`:

```gts
<nav aria-label="Primary" class="ms-4 flex flex-1 items-center gap-1 max-md:hidden">
  <LinkTo @route="projects" class={{LINK}}>Projects</LinkTo>
  <LinkTo @route="team" class={{LINK}}>Team</LinkTo>
</nav>
```

`LinkTo` sets `aria-current="page"` on the link of the current route, and the classes of the
link style that state. In the sheet, keep the second `click` listener that closes it.

## Accessibility

- The shell has one `<main>` and one `<h1>` (the title of the `Page`). The header is the
  banner, and the footer is the content information landmark.
- The row of links is a navigation landmark with the name `Primary`. The sheet has the same
  links in a landmark of the same name. Only one of the two shows at a time. The links in the
  footer are in a landmark with the name `Footer`.
- The first element is the link `Skip to main content`.
- The link of the current screen has `aria-current="page"`.
- The menu button has the name `Open menu`, and the user menu has the name `Account`.
- The Sheet's `@side` is a physical side. The page reads the text direction
  ([Direction](/primitives/direction.md)). Where the text runs right to left, the page opens the
  sheet from the right.
- The initials in the avatar use `bg-primary` and `text-primary-foreground`. They then have
  the contrast that WCAG AA requires. The default colours of the Avatar fallback do not have this
  contrast.

## Testing

The test of the shell uses `AppShellHarness` as a page object. The children of the page object are
`PageHarness`, `SheetHarness` and `DropdownMenuHarness`. The test also uses `CardHarness` and
`EmptyHarness`. See the Test tab.
