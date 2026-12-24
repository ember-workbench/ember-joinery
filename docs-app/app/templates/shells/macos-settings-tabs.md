# macOS settings tabs

A settings window with its panes as tabs in the toolbar.

<Example @name="macos-settings-tabs" @title="macos-settings-tabs" @block={{true}} @blockHeight={{760}} />

[Tabs](/components/tabs.md) go round a [Window Frame](/components/window-frame.md) with the
`settings` variant, which is in the middle of a backdrop. The frame has an `expanded`
[Title Bar](/components/title-bar.md). The title is the name of the current pane. The toolbar row
holds the list of tabs in its centre. Each tab is an icon over a label.

The body shows the panel of the current tab, with groups of rows. A row has a
[Label](/components/label.md) at the start. At the end, it has a [Switch](/components/switch.md), a
[Select](/components/select.md), an [Input](/components/input.md) or a
[Button](/components/button.md). Pick 375 to see the shell on a phone. Press Glass to see the shell
as glass.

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

| File                                      | What it is                                                    |
| ----------------------------------------- | ------------------------------------------------------------- |
| `macos-settings-tabs.gts`                 | The page: the backdrop, the tabs, the frame, the current pane |
| `macos-settings-tabs/settings-group.gts`  | `Group`, `Row` and `Choice`: the parts of a form              |
| `macos-settings-tabs/general-pane.gts`    | The General pane                                              |
| `macos-settings-tabs/appearance-pane.gts` | The Appearance pane                                           |
| `macos-settings-tabs/accounts-pane.gts`   | The Accounts pane                                             |
| `macos-settings-tabs/advanced-pane.gts`   | The Advanced pane                                             |
| `macos-settings-tabs/data.ts`             | The sample data: the panes, the options and the accounts      |

The page keeps the current pane in a tracked property, `pane`, and gives it to the Tabs as
`@value`. The window thus opens on the last pane while the component exists. Keep `pane` in a
service or in `localStorage` to restore it after a restart.

The controls of the sample keep their own state. A pane starts again when the user comes back to it.
In your app, give each control its value from your settings (`@checked`, `@value`). Write each
change back.

This shell is a window in a page, so its frame does not have `@fill`. In a real settings
window of an Electron or Tauri app, remove the backdrop. Add `@fill={{true}}`.

The `controls` constant at the top of the page sets the `@controls` argument of the title bar.
Keep `none` in a browser tab. Use `start` in a macOS Electron or Tauri window with a hidden
title bar. The bar then keeps room at its start for the window's own controls. Use `overlay` in
an installed desktop PWA with the Window Controls Overlay.

## Phone mode

This shell has no sidebar, so it has no drawer. Below 768px the window fills the screen. It has the
full width and at least the full height. It has no border, radius or shadow. The four tabs
stay in the toolbar row, and each tab is more than 44px high. The rows are 48px high.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your
app (see [Materials](/getting-started/materials.md)). The title bar is then glass. A Window Frame's
body does not go below its bars, so the bar shows the window's background. The
forms are content: they stay opaque. The scroll edge of the bar is `hard`, the desktop style.

## With the router

In an app with a router, each pane can be a route. Remove `pane` and the Tabs. Put `{{outlet}}` in
the `<main>`. Make each tab a `LinkTo` in a `<nav>`:

```gts
<nav aria-label="Settings" class="flex justify-center gap-1">
  <LinkTo @route="settings.appearance" class={{TAB}}>
    <Icon @icon={{Palette}} class="size-5" />
    <span>Appearance</span>
  </LinkTo>
</nav>
```

`LinkTo` sets `aria-current="page"` on the link of the current route. The links are then
links, not tabs: they do not have the arrow keys of a tab list.

## Accessibility

- The shell has one `<main>` (the body of the window) and one `<h1>` (the name of the current
  pane).
- The frame has no name. A `<section>` with a name is a region landmark, and a `<main>` must
  not be in a landmark.
- The tab list has the name `Settings`. It has one tab stop. The arrow keys move between the tabs
  and show each pane. `Tab` goes to the pane.
- Each group is a `<fieldset>` with a `<legend>`. Each control has a `<label>`, and a click on
  the label uses the control.
- Each `Sign out` button has the address of its account in its name.

## Testing

The test of the shell uses `TabsHarness` as a page object. The children of the page object are
`WindowFrameHarness` and `TitleBarHarness`. The test also uses `SwitchHarness`. See the Test tab.
