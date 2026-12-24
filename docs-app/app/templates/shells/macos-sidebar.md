# macOS sidebar

A desktop window with a source list that runs the full height of the window, and a content area.

<Example @name="macos-sidebar" @title="macos-sidebar" @block={{true}} @blockHeight={{760}} />

A [Window Frame](/components/window-frame.md) fills the viewport, as the window of an Electron or
Tauri app does. Its body holds a [Split View](/components/split-view.md) with two columns. The
sidebar column is a material. It has a small [Title Bar](/components/title-bar.md) with a filter
[Input](/components/input.md). It also has a source list with two sections and two levels.

The detail column has a unified Title Bar with the sidebar toggle, the title, and two
[Buttons](/components/button.md). Below the bar are the notes of the current folder, or an
[Empty](/components/empty.md) state. Pick 375 to see the shell on a phone. Press Glass to see the
shell as glass.

## Installation

No package exports the shells. Copy the files of the shell into your app. The Template tab shows
each file. The Copy button copies all the files. The shell uses `@ember-joinery/ember` and the
icons of lucide:

```bash
pnpm add @ember-joinery/ember lucide
```

The shell uses Tailwind utilities for its layout. See
[Installation](/getting-started/installation.md) for a Tailwind app.

## Files

| File                            | What it is                                                         |
| ------------------------------- | ------------------------------------------------------------------ |
| `macos-sidebar.gts`             | The page: the frame, the split view, the two title bars, the state |
| `macos-sidebar/source-list.gts` | `SourceList`: the sections of folders, and the link of each folder |
| `macos-sidebar/note-list.gts`   | `NoteList`: the notes of the current folder, or the empty state    |
| `macos-sidebar/data.ts`         | The sample data: the sections, the folders and the notes           |

The page keeps the current folder in a tracked property, `folder`. Each link calls `navigate`
with the id of its folder.

The `controls` constant at the top of the page sets the `@controls` argument of the title
bars. Keep `none` in a browser tab. Use `start` in a macOS Electron or Tauri window with a
hidden title bar. The bar at the start of the window then keeps room for the window's own
controls. Use `overlay` in an installed desktop PWA with the Window Controls Overlay. The
detail's bar gets the room only when the sidebar does not show beside it.

The example gives the Split View `@cookieName={{false}}`, so that the previews of the guide do
not share their state. Remove it in your app. The view then keeps its visibility and the width
of the sidebar in a cookie.

## Phone mode

This shell uses the **drawer** mode, in the form of the Split View's compact stack. Below 768px
the view shows one column at a time. The source list is the first screen. A link shows its
folder, and the back button in the title bar returns to the list. The links, the filter field
and the buttons of the title bar are 44px high.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your app
(see [Materials](/getting-started/materials.md)). The detail's title bar is sticky, so the notes
scroll below the glass bar.

The sidebar column is a material with the `sidebar` surface. It has
`data-material-blending="behind-window"`, so with `data-jn-material="native"` the vibrancy of the
window shows through it. The small bar in the sidebar is not a material of its own
(`data-jn-material="opaque"` and a transparent colour). A material must not be in a material. The
scroll edge of the bars is `hard`, the desktop style.

## With the router

In an app with a router, each folder is a route. Remove `folder` and `navigate`. Put `{{outlet}}` in
the place of `NoteList`. Make each link a `LinkTo`:

```gts
<LinkTo @route="folder" @model={{@folder.id}} class={{LINK}} {{on "click" (fn @show "detail")}}>
  <Icon @icon={{@folder.icon}} class="size-4 shrink-0" />
  <span class="truncate">{{@folder.title}}</span>
</LinkTo>
```

`@show` is the Split View's `showColumn`, which moves the stack of a phone to the content.
`LinkTo` sets `aria-current="page"` on the link of the current route.

## Accessibility

- The shell has one `<main>` (the detail column) and one `<h1>` (the title of the title bar).
  The sidebar column is a navigation landmark with the name `Folders`.
- The frame has no name. A `<section>` with a name is a region landmark, and a `<main>` must
  not be in a landmark. The title of the document names the window.
- The link of the current folder has `aria-current="page"`. Each section of the list is a
  list with the name of its caption.
- The buttons that show only an icon have an `aria-label`. The toggle has `aria-expanded`.
- The separator between the columns is in the tab order. The arrow keys move it.
- Each control works with the keyboard alone: `Tab` moves through the filter field, the links
  and the buttons.

## Testing

The test of the shell uses `WindowFrameHarness` as a page object. The children of the page object
are `SplitViewHarness`, `TitleBarHarness` and `InputHarness`. See the Test tab.
