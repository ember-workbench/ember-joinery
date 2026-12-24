# macOS document

A document window with a compact title bar, an editor that fills the window, and a status bar.

<Example @name="macos-document" @title="macos-document" @block={{true}} @blockHeight={{760}} />

A [Window Frame](/components/window-frame.md) fills the viewport, as the window of an Electron or
Tauri app does. It has a `unified-compact` [Title Bar](/components/title-bar.md). The bar holds the
name of the document, the subtitle `Edited` while there are changes, and a Save
[Button](/components/button.md). The body is one [Textarea](/components/textarea.md). The
[Status Bar](/components/status-bar.md) has a live message (`Saved` or `Not saved`) and the line and
the column of the caret. It also has a [Select](/components/select.md) for the encoding.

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

| File                                 | What it is                                                        |
| ------------------------------------ | ----------------------------------------------------------------- |
| `macos-document.gts`                 | The page: the frame, the title bar, and the state of the document |
| `macos-document/editor.gts`          | `Editor`: the text area in the `<main>`                           |
| `macos-document/document-status.gts` | `DocumentStatus`: the status bar and the encoding control         |
| `macos-document/data.ts`             | The sample data: the name, the text and the encodings             |

The page keeps the text, the place of the caret, the encoding and `edited` in tracked
properties. `save` sets `edited` to `false`. Write the file there.

The `controls` constant at the top of the page sets the `@controls` argument of the title bar.
Keep `none` in a browser tab. Use `start` in a macOS Electron or Tauri window with a hidden
title bar. The bar then keeps room at its start for the window's own controls. Use `overlay` in
an installed desktop PWA with the Window Controls Overlay.

## Phone mode

This shell has no sidebar, so it has no drawer: the window fills the screen. Below 768px the
title bar and the status bar are 44px high. So are the Save button and the encoding control. The
status bar avoids the home indicator (`--jn-safe-bottom`).

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your
app (see [Materials](/getting-started/materials.md)). The title bar and the status bar are then
glass. A Window Frame's body does not go below its bars, so the bars show the window's background.
The editor is content: it stays opaque. The scroll edge of the bars is `hard`, the desktop style.

## With the router

This shell has no navigation: a document window is one route. Give the page the model of the
route. Put its text in the place of `TEXT`. If each document has a route, a link to a
document is a `LinkTo`:

```gts
<LinkTo @route="document" @model={{document.id}}>{{document.name}}</LinkTo>
```

## Accessibility

- The shell has one `<main>` (the editor) and one `<h1>` (the name of the document).
- The frame has no name. A `<section>` with a name is a region landmark, and a `<main>` must
  not be in a landmark. The title of the document names the window.
- The message in the status bar is a polite live region (`role="status"`). It is in the page
  from the start, and only its text changes, so assistive technology announces `Saved`.
- The text area has the name `Text of the document`. The Save button and the encoding control
  have an `aria-label`.
- The encoding control uses the main text colour, not the muted colour of the status bar. This shows
  that it is a control.
- `Tab` moves from the Save button to the editor and to the encoding control. A text area
  keeps `Tab` for focus, so it is not a keyboard trap.

## Testing

The test of the shell uses `WindowFrameHarness` as a page object. The children of the page object
are `TitleBarHarness`, `StatusBarHarness`, `TextareaHarness` and `SelectHarness`. See the Test tab.
