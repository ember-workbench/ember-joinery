# macOS three pane

A desktop window with three columns: a sidebar, a content list and a detail, as a mail app has.

<Example @name="macos-three-pane" @title="macos-three-pane" @block={{true}} @blockHeight={{760}} />

A [Window Frame](/components/window-frame.md) fills the viewport, as the window of an Electron or
Tauri app does. A unified [Title Bar](/components/title-bar.md) is across the window. Its leading
part holds the sidebar button. Its centre holds a [Toolbar](/components/toolbar.md) with the
actions. Its trailing part holds a search [Input](/components/input.md).

The body holds a [Split View](/components/split-view.md) with three columns that the user can
resize. The columns are the mailboxes (a material), the messages (a listbox), and the selected
message. An [Empty](/components/empty.md) state shows where there is no message. Pick 375 to see the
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

| File                                | What it is                                                       |
| ----------------------------------- | ---------------------------------------------------------------- |
| `macos-three-pane.gts`              | The page: the frame, the title bar, the split view and the state |
| `macos-three-pane/mailbox-list.gts` | `MailboxList`: the link of each mailbox                          |
| `macos-three-pane/message-list.gts` | `MessageList`: the listbox of messages and its keys              |
| `macos-three-pane/message-view.gts` | `MessageView`: the selected message, or the empty state          |
| `macos-three-pane/data.ts`          | The sample data: the mailboxes and the messages                  |

The page keeps the current mailbox and the selected message in tracked properties. It also keeps the
search text and the visibility of the columns there. The sidebar button changes `visibility`, and
the Split View gets it as `@visibility`. Archive and Delete move the selected message to a mailbox.

The `controls` constant at the top of the page sets the `@controls` argument of the title bar.
Keep `none` in a browser tab. Use `start` in a macOS Electron or Tauri window with a hidden
title bar. The bar then keeps room at its start for the window's own controls. Use `overlay` in
an installed desktop PWA with the Window Controls Overlay.

The example gives the Split View `@cookieName={{false}}`, so that the previews of the guide do
not share their state. Remove it in your app. The view then keeps the widths of its columns in
a cookie.

## Phone mode

This shell uses the **drawer** mode, in the form of the Split View's compact stack. Below 768px
the view shows one column at a time: the mailboxes, then the messages, then the message. A back
button at the top of a column returns to the column before. The sidebar button and the search
field of the title bar do not show. The search field is at the top of the messages. The links,
the buttons and the fields are 44px high.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your app
(see [Materials](/getting-started/materials.md)). The title bar is then glass. A Window Frame's body
does not go below its bars, so the bar shows the window's background.

The sidebar column is a material with the `sidebar` surface. It has
`data-material-blending="behind-window"`, so with `data-jn-material="native"` the vibrancy of the
window shows through it. The scroll edge of the bar is `hard`, the desktop style.

## With the router

In an app with a router, each mailbox is a route. The selected message is a child route or
a query parameter. Remove `mailbox` and `navigate`. Make each link a `LinkTo`:

```gts
<LinkTo @route="mailbox" @model={{mailbox.id}} class={{LINK}} {{on "click" (fn @show "content")}}>
  <Icon @icon={{mailbox.icon}} class="size-4 shrink-0" />
  <span class="truncate">{{mailbox.title}}</span>
</LinkTo>
```

`@show` is the Split View's `showColumn`, which moves the stack of a phone to the messages.
`LinkTo` sets `aria-current="page"` on the link of the current route.

## Accessibility

- The shell has one `<main>` (the detail column) and one `<h1>` (the title of the title bar).
  The sidebar column is a navigation landmark with the name `Mailboxes`. The content column
  is a region with the name `Messages`.
- The frame has no name. A `<section>` with a name is a region landmark, and a `<main>` must
  not be in a landmark. The title of the document names the window.
- The list of messages is a listbox with one tab stop. The up and down arrows, `Home` and
  `End` move the selection, and the detail shows the selected message. `Enter` opens the
  message on a phone. `aria-activedescendant` names the selected option.
- The Toolbar has one tab stop, and the arrow keys move between its buttons.
- The message scrolls and holds no control, so it is in the tab order.
- The buttons that show only an icon have an `aria-label`. The sidebar button has
  `aria-expanded`.
- The text of a selected message uses `text-accent-foreground`. It then has the contrast
  that WCAG AA requires on the accent colour.

## Testing

The test of the shell uses `WindowFrameHarness` as a page object. The children of the page object
are `TitleBarHarness`, `ToolbarHarness` and `SplitViewHarness`. The test also uses `InputHarness`.
See the Test tab.
