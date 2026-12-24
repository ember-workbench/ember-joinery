# Tablet inspector

A tablet app frame for a document: a canvas, and an inspector for the selected item.

<Example @name="ipados-inspector" @title="ipados-inspector" @block={{true}} @blockHeight={{800}} />

An [Inspector](/components/inspector.md) fills the window. Its content is the document: a grid of
frames below a [Navigation Bar](/components/navigation-bar.md). The bar holds the trigger of the
inspector. The pane at the end shows the fields of the selected frame. It has an
[Input](/components/input.md), a [Toggle Group](/components/toggle-group.md) and a
[Textarea](/components/textarea.md) in [Fields](/components/field.md). A change in a field changes
the document at once.

The shell has the structure of a tablet app, with Joinery's theme and the icons of lucide. Pick 375
to see the shell on a phone. Press Glass to see the shell as glass.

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

| File                                | What it is                                                        |
| ----------------------------------- | ----------------------------------------------------------------- |
| `ipados-inspector.gts`              | The page: the inspector, the bar, the frames and the selection    |
| `ipados-inspector/frame-grid.gts`   | `FrameGrid`: the document, a grid of buttons that select a frame  |
| `ipados-inspector/frame-fields.gts` | `FrameFields`: the fields of the selected frame, in the inspector |
| `ipados-inspector/data.ts`          | The sample data: the frames of a storyboard                       |

The page keeps the frames and the number of the selected frame in tracked properties.
`change` puts a new value in the selected frame.

The example sets `@cookieName={{false}}`, so the previews of this guide do not share their
state. Remove it in your app. The inspector then keeps its open state in a cookie.

## Phone mode

This shell has no navigation, so it needs no drawer and no tab bar. Its phone mode is the **sheet**
of the Inspector. An inspector narrower than 768px shows the pane in a sheet that comes from the
bottom. The sheet is closed at the start. The trigger in the bar opens it. The inspector measures
its own width, not the width of the window.

The grid has two columns. The trigger and the controls in the sheet are 44px high.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your
app (see [Materials](/getting-started/materials.md)). The bar is a material, and the document
scrolls below it, with a `soft` scroll edge. The pane is a material too
(`@material={{true}}`), with the `sidebar` surface. On a phone, the sheet keeps the look of a
sheet. The frames stay opaque.

## With the router

This shell has no navigation. Make the document a route. Keep the selected frame in a
query parameter, so that a link can open a frame. A link back to the list of documents goes at
the start of the bar:

```gts
<bar.Leading>
  <LinkTo @route="documents" aria-label="All documents">…</LinkTo>
</bar.Leading>
```

## Accessibility

- The document is the one `<main>`, with the name `Storyboard`. The title in the bar is the
  one `<h1>`.
- The pane is an `<aside>` with the name `Frame`. On a phone it is a modal dialog with the
  same name. Its title is an `<h2>`.
- Each frame is a button with `aria-pressed`. The large number in it is a decoration, with
  `aria-hidden="true"`. The name of the button is the title of the frame and its shot.
- The trigger has `aria-expanded`, and `aria-controls` or `aria-haspopup="dialog"`.
- Each field has a label. The "Shot" control is a group of radio buttons with a name.
- The text in the pane has the main colour, because muted text on glass can be too light.
- When the pane closes with focus in it, focus moves to the trigger.

## Testing

The test of the shell uses `InspectorHarness` as a page object. The child of the page object is
`NavigationBarHarness`. The test also uses `InputHarness` and `ToggleGroupHarness` for the fields.
See the Test tab. The test covers the selection, a change in the fields and the sheet at 375px. It
also covers the right-to-left layout and the materials.
