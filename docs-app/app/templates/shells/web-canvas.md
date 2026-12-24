# Canvas

A full-bleed workspace: a board of columns, with floating controls over it.

<Example @name="web-canvas" @title="web-canvas" @block={{true}} @blockHeight={{800}} />

The shell is a fullscreen [App Shell](/components/app-shell.md) with a compact header and a board as
its content. The board is a kanban: columns of [Cards](/components/card.md) that scroll sideways. It
has no drag and drop. Each card has a "Move to" [Dropdown Menu](/components/dropdown-menu.md). Thus
the keyboard and a pointer move a card in the same way.

A vertical [Toolbar](/components/toolbar.md) floats at the start of the board. A zoom control floats
at the bottom end. Pick 375 to see the shell on a phone. Press Glass to see the shell as glass.

## Installation

No package exports the shells. Copy the files from the Template tab into your app. The
shell uses these packages:

```bash
pnpm add @ember-joinery/ember @ember-joinery/primitives lucide
```

The shell uses Tailwind utilities for its layout. See
[Installation](/getting-started/installation.md) for a Tailwind app.

## Files

| File                          | What it is                                                           |
| ----------------------------- | -------------------------------------------------------------------- |
| `web-canvas.gts`              | The page: the shell, the cards, the current tool and the zoom        |
| `web-canvas/board-column.gts` | `BoardColumn`: one column, its cards, and each card's "Move to" menu |
| `web-canvas/tool-rail.gts`    | `ToolRail`: the floating toolbar, a column or a row                  |
| `web-canvas/zoom-control.gts` | `ZoomControl`: the floating zoom buttons and the percentage          |
| `web-canvas/data.ts`          | The columns, the cards and the tools                                 |

The zoom sets the CSS `zoom` property on the columns. A menu that opens while the zoom is not
100% can be a small distance from its button.

## Phone mode

This shell has no navigation, so it needs no drawer and no tab bar. Below the `md` breakpoint, each
column is almost as wide as the screen. The board scrolls sideways with scroll snap. The floating
toolbar becomes a horizontal bar above the bottom safe area (`--jn-safe-bottom`). The zoom control
is above the bar.

The toolbar's arrow keys change with it: left and right, not up and down. The page component reads
the width of its own window for this (`isPhone`).

In this guide's preview frame, the arrow keys do not move along the toolbar. The roving focus
reads the focus of the page, not of the frame. In an app, which has no frame, the keys work.

## Glass

The header, the toolbar (`data-material="popover"`) and the zoom control are materials. The
shell is fullscreen, so the board scrolls below all three. The columns and the cards stay
opaque. See [Materials](/getting-started/materials.md).

## With the router

This shell has no navigation. Make the board a route with the document's id. Load the cards
in its model. A link back to the list of documents goes in the header:

```gts
<LinkTo @route="boards" aria-label="All boards">…</LinkTo>
```

## Accessibility

- The board is a `role="region"` with the name `Board` and `tabindex="0"`, so the arrow keys
  scroll it. The `<main>` does not scroll, so it is not in the tab order.
- Each column is a region with its heading as its name. Each card's title is an `<h3>`.
- Each "Move to" button has a name with the card's title. The menu lists the other columns.
- The toolbar is one tab stop. The arrow keys move between its tools, and the current tool has
  `aria-pressed="true"`.
- The zoom control is a `role="group"` with a name. Its percentage is an `<output>`.
- The document title is the page's one `<h1>`, in the header.

## Testing

The shell's test uses `AppShellHarness` as the base of a page object. The test also uses
`ToolbarHarness`, `DropdownMenuHarness` and `ButtonHarness`. See the Test tab. The test covers the
board, the toolbar's keys, the zoom and a card's move. It also covers the phone layout at 375px, the
right-to-left layout and the materials.
