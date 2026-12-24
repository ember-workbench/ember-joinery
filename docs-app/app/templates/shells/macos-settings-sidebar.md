# macOS settings sidebar

A settings window with a list of panes in a sidebar, and a pane of grouped rows.

<Example @name="macos-settings-sidebar" @title="macos-settings-sidebar" @block={{true}} @blockHeight={{760}} />

A [Window Frame](/components/window-frame.md) fills the viewport, as the window of an Electron or
Tauri app does. Its body holds a [Split View](/components/split-view.md) with two columns of fixed
width. The sidebar column is a material. It has a small [Title Bar](/components/title-bar.md) with a
search [Input](/components/input.md). It also has a link for each pane, with its icon on a coloured
tile.

The detail column has a unified Title Bar. The bar holds the Back and Forward
[Buttons](/components/button.md) of a history, and the name of the pane. Below the bar is the form
of the pane, with groups of rows. A row has a [Label](/components/label.md) at the start and a
[Switch](/components/switch.md) or a [Select](/components/select.md) at the end. A line is between
two rows.

Pick 375 to see the shell on a phone. Press Glass to see the shell as glass.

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

| File                                       | What it is                                                   |
| ------------------------------------------ | ------------------------------------------------------------ |
| `macos-settings-sidebar.gts`               | The page: the frame, the split view, the history, the values |
| `macos-settings-sidebar/pane-list.gts`     | `PaneList`: the link of each pane                            |
| `macos-settings-sidebar/settings-form.gts` | `SettingsForm`: the groups and the rows of a pane            |
| `macos-settings-sidebar/data.ts`           | The sample data: the panes, their groups and their rows      |

The page keeps the panes that the user saw in `history`. It keeps the place of the current pane in
`index`. A link adds its pane after the current one. Back and Forward change `index`.

The page keeps each value that the user changes in `values`. Thus a pane shows the same values when
the user comes back to it. In your app, read and write your settings there.

The colours of the icon tiles are decoration. They are the only colours in the shell that are
not theme tokens.

The `controls` constant at the top of the page sets the `@controls` argument of the title
bars. Keep `none` in a browser tab. Use `start` in a macOS Electron or Tauri window with a
hidden title bar. The bar at the start of the window then keeps room for the window's own
controls. Use `overlay` in an installed desktop PWA with the Window Controls Overlay.

The example gives the Split View `@cookieName={{false}}`, so that the previews of the guide do
not share their state. Remove it in your app.

## Phone mode

This shell uses the **drawer** mode, in the form of the Split View's compact stack. Below 768px
the window fills the screen and shows one column at a time. The list of panes is the first
screen. A link shows its pane, and the back button in the title bar returns to the list. The
Back and Forward buttons of the history do not show on a phone. The links, the search field
and the back button are 44px high, and the rows are 48px high.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your app
(see [Materials](/getting-started/materials.md)). The detail's title bar is sticky, so the form
scrolls below the glass bar.

The sidebar column is a material with the `sidebar` surface. It has
`data-material-blending="behind-window"`, so with `data-jn-material="native"` the vibrancy of the
window shows through it. The small bar in the sidebar is not a material of its own
(`data-jn-material="opaque"` and a transparent colour). A material must not be in a material. The
scroll edge of the bars is `hard`, the desktop style.

## With the router

In an app with a router, each pane is a route, and the router keeps the history. Remove
`history`, `index` and `navigate`. Put `{{outlet}}` in the place of `SettingsForm`. Make
each link a `LinkTo`:

```gts
<LinkTo @route="settings.pane" @model={{pane.id}} class={{LINK}} {{on "click" (fn @show "detail")}}>
  <span class="flex size-6 items-center justify-center rounded-md text-white {{pane.tint}}">
    <Icon @icon={{pane.icon}} class="size-4" />
  </span>
  <span class="truncate">{{pane.title}}</span>
</LinkTo>
```

`@show` is the Split View's `showColumn`, which moves the stack of a phone to the pane. Back
and Forward then call `history.back()` and `history.forward()`. `LinkTo` sets
`aria-current="page"` on the link of the current route.

## Accessibility

- The shell has one `<main>` (the detail column) and one `<h1>` (the name of the current
  pane). The sidebar column is a navigation landmark with the name `Settings`.
- The frame has no name. A `<section>` with a name is a region landmark, and a `<main>` must
  not be in a landmark. The title of the document names the window.
- The link of the current pane has `aria-current="page"`.
- Back and Forward have an `aria-label`, and they are disabled when the history has no pane in
  that direction.
- Each group is a `<fieldset>` with a `<legend>`. Each control has a `<label>`, and a click on
  the label uses the control.
- The icon tiles are decoration: the name of the pane is the text of the link.

## Testing

The test of the shell uses `WindowFrameHarness` as a page object. The children of the page object
are `SplitViewHarness`, `TitleBarHarness` and `InputHarness`. The test also uses `SwitchHarness`.
See the Test tab.
