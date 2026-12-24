# macOS inspector

A document window with an inspector at its end, a toolbar row and a status bar.

<Example @name="macos-inspector" @title="macos-inspector" @block={{true}} @blockHeight={{760}} />

An [Inspector](/components/inspector.md) goes round a [Window Frame](/components/window-frame.md).
The frame fills the content of the inspector, as the window of an Electron or Tauri app does. The
frame has an `expanded` [Title Bar](/components/title-bar.md). The title row holds the inspector's
trigger. Below it is a row with a [Toolbar](/components/toolbar.md).

The body is the canvas with the document. A [Status Bar](/components/status-bar.md) shows the word
count and a zoom control. The pane of the inspector is a material with [Tabs](/components/tabs.md)
for two panels, Format and Arrange. The panels hold [Select](/components/select.md),
[Input](/components/input.md) and [Switch](/components/switch.md) controls. Pick 375 to see the
shell on a phone. Press Glass to see the shell as glass.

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

| File                                   | What it is                                                    |
| -------------------------------------- | ------------------------------------------------------------- |
| `macos-inspector.gts`                  | The page: the inspector, the frame, the bars and the zoom     |
| `macos-inspector/document-toolbar.gts` | The Toolbar of the title bar's second row                     |
| `macos-inspector/canvas.gts`           | `Canvas`: the document as one page                            |
| `macos-inspector/format-panel.gts`     | The Format panel of the inspector                             |
| `macos-inspector/arrange-panel.gts`    | The Arrange panel of the inspector                            |
| `macos-inspector/data.ts`              | The sample data: the document, the fonts and the line spacing |

The Inspector is the root, not the frame. Its `Trigger` must be inside the Inspector, and the
trigger is in the title bar of the frame. The pane thus runs the full height of the window,
beside the title bar and the status bar.

The `controls` constant at the top of the page sets the `@controls` argument of the title bar. Keep
`none` in a browser tab. Use `start` in a macOS Electron or Tauri window with a hidden title bar.
The bar then keeps room at its start for the window's own controls. Use `overlay` in an installed
desktop PWA with the Window Controls Overlay.

With `overlay`, the controls of the window can be over the top of the pane. Give the pane a padding
at its top.

The example gives the Inspector `@cookieName={{false}}`, so that the previews of the guide do
not share their state. Remove it in your app. The inspector then keeps its open state in a
cookie.

## Phone mode

This shell has no sidebar, so it has no drawer. Below 768px the pane of the inspector is a
[Sheet](/components/sheet.md) that comes from the bottom, closed at the start. The trigger in
the title bar opens it, and `Escape` or its close button closes it. The toolbar row scrolls
sideways if it does not fit. The buttons, the tabs and the fields are 44px high. The status
bar is 44px high for its zoom buttons.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your app
(see [Materials](/getting-started/materials.md)). The title bar and the status bar are then glass. A
Window Frame's body does not go below its bars, so the bars show the window's background.

The pane is a material with the `sidebar` surface (`@material={{true}}`). The canvas is content: it
stays opaque. The scroll edge of the bars is `hard`, the desktop style.

## With the router

This shell has no navigation: a document window is one route. Put the route's `{{outlet}}` in
the body of the frame in the place of `Canvas`. If each document has a route, a link to a
document is a `LinkTo`:

```gts
<LinkTo @route="document" @model={{document.id}}>{{document.title}}</LinkTo>
```

## Accessibility

- The shell has one `<main>` (the canvas) and one `<h1>` (the title of the title bar). The pane
  is an `<aside>` with the name `Inspector`. On a phone it is a modal dialog with the same
  name.
- The frame has no name. A `<section>` with a name is a region landmark, and a `<main>` must
  not be in a landmark. The title of the document names the window.
- The trigger has `aria-expanded`. When the pane closes with focus in it, focus moves to the
  trigger.
- The Toolbar has one tab stop, and the arrow keys move between its buttons. The Tabs follow
  the tabs pattern: the arrow keys move between the two tabs.
- The canvas scrolls and holds no control, so the body of the frame is in the tab order
  (`tabindex="0"`).
- Each control of a panel has a `<label>`. The zoom buttons have an `aria-label`.

## Testing

The test of the shell uses `InspectorHarness` as a page object. The children of the page object are
`WindowFrameHarness`, `TitleBarHarness`, `ToolbarHarness` and `StatusBarHarness`. The test also uses
`TabsHarness`, and the inspector's `SheetHarness` on a phone. See the Test tab.
