# Web mail

The three-column mail layout: the mailboxes, the messages of a mailbox, and one message.

<Example @name="web-mail" @title="web-mail" @block={{true}} @blockHeight={{800}} />

The shell is a fullscreen [App Shell](/components/app-shell.md) with a compact header (3rem). The
content is a three-column [Split View](/components/split-view.md). The first column holds the
folders with their unread counts, and the labels. The second column holds a search
[Input](/components/input.md), an unread [Toggle](/components/toggle.md) and the messages as a
listbox. The third column holds a [Toolbar](/components/toolbar.md) of actions, the message, and a
reply box (a [Textarea](/components/textarea.md) and a [Button](/components/button.md)). Each line
between two columns moves.

Pick 375 to see the shell on a phone. Press Glass to see the shell as glass.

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

| File                        | What it is                                                         |
| --------------------------- | ------------------------------------------------------------------ |
| `web-mail.gts`              | The page: the shell, the split view, and the state of the mailbox  |
| `web-mail/folder-list.gts`  | `FolderList`: the folders with their unread counts, and the labels |
| `web-mail/message-list.gts` | `MessageList`: the search, the unread filter and the listbox       |
| `web-mail/message-view.gts` | `MessageView`: the toolbar, the message and the reply box          |
| `web-mail/data.ts`          | The sample data: the mailboxes and the messages                    |

The page keeps the current mailbox, the selected message, the search text and the unread
filter in tracked properties. A message that the user opens is not unread after that.

The example has `@cookieName={{false}}` on the `SplitView`, so the previews in the guide do not
share their state. Remove it in an app. The split view then keeps the widths of its columns in
a cookie.

## Phone mode

This shell uses the **stack** of the `SplitView`. A view narrower than 768px shows one column
at a time: the mailboxes, then the messages, then the message. A mailbox calls
`showColumn("content")` and a message calls `showColumn("detail")`. The split view's
`BackButton` in the second and the third column goes one column back. The header stays, with
the name of the mailbox and the Compose button as an icon. The links, the rows and the buttons
are 44px high or more.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your
app (see [Materials](/getting-started/materials.md)). The header is then glass. The first
column is a material too (`@material={{true}}` on `view.Sidebar`). The columns scroll by
themselves, below the header: a split view gives each column its own scroll container.

## With the router

In an app with a router, a mailbox is a route and a message is a route below it. Remove
`mailbox`, `selected` and their actions. Put `{{outlet}}` in the `Detail`. Make each link
of the first column a `LinkTo`:

```gts
<LinkTo
  @route="mailbox"
  @model="inbox"
  class="…"
  {{on "click" (fn view.showColumn "content")}}
>
  <Icon @icon={{Inbox}} class="size-4" />
  Inbox
</LinkTo>
```

`LinkTo` sets `aria-current="page"` on the link of the current mailbox. In the listbox, call
`router.transitionTo("mailbox.message", message.id)` where the example calls `select`.

## Accessibility

- The shell has one `<main>` and one `<h1>`: the name of the mailbox, in the header. The
  subject of the message is an `<h2>`, so each screen of the phone layout has the `<h1>`.
- Each column of the split view is a region with a name: `Mailboxes`, `Messages` and
  `Message`. The first column also holds a navigation landmark with the name `Mailboxes`.
- The first element is the link `Skip to main content`.
- The messages are a `listbox` with one tab stop. The up and down arrows, `Home` and `End`
  move the selection, and focus moves with it. `Enter` or `Space` shows the message, which is
  necessary only in the phone layout.
- An unread message has the hidden text `Unread.` before the name of its sender. The count of
  a folder has the hidden text `unread`.
- The toolbar is one tab stop, and the arrow keys move in it. Each of its buttons has an
  `aria-label`.
- The text after a sent reply is a `status`, so assistive technology announces it.
- Each line between two columns is a separator that the arrow keys, `Home` and `End` move.
- The rows use the main text colour. Muted text on the selected row does not have the contrast
  that WCAG AA requires.

## Testing

The test of the shell uses `AppShellHarness` as a page object. The children of the page object are
`SplitViewHarness`, `InputHarness`, `ToggleHarness`, `ToolbarHarness` and `TextareaHarness`. See
the Test tab.
