# Tablet split view, three columns

A tablet app frame with three columns: a sidebar, a list, and a detail.

<Example @name="ipados-split-three" @title="ipados-split-three" @block={{true}} @blockHeight={{800}} />

A [Split View](/components/split-view.md) fills the window. The sidebar is a list of queues. The
content column is the list of the conversations in a queue. The detail is one conversation, with an
[Avatar](/components/avatar.md) and its messages, or an [Empty](/components/empty.md) state. The
list and the detail each have a [Navigation Bar](/components/navigation-bar.md).

The bar of the detail has a [Toggle Group](/components/toggle-group.md) with the name "Columns". It
sets the `@mode` of the view, so you can see the three behaviors of the sidebar. The shell has the
structure of a tablet app, with Joinery's theme and the icons of lucide. Pick 375 to see the shell
on a phone. Press Glass to see the shell as glass.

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

| File                                   | What it is                                                           |
| -------------------------------------- | -------------------------------------------------------------------- |
| `ipados-split-three.gts`               | The page: the split view, the bars, the mode, and the current ticket |
| `ipados-split-three/queue-list.gts`    | `QueueList`: the links of the sidebar                                |
| `ipados-split-three/ticket-list.gts`   | `TicketList`: the rows of the content column                         |
| `ipados-split-three/ticket-detail.gts` | `TicketDetail`: the messages of a conversation, or the empty state   |
| `ipados-split-three/data.ts`           | The sample data: the queues and the conversations                    |

The page keeps the queue, the conversation and the mode in tracked properties. An app uses one
mode. Remove the "Columns" control and the `mode` property. Give `@mode` a fixed value.

The example sets `@cookieName={{false}}`, so the previews of this guide do not share their
state. Remove it in your app.

## The three modes

The mode has an effect only when the view is too narrow for its columns side by side. The
sidebar needs 256px and the list needs 320px. The detail asks for 720px (`@minWidth`). Thus
the mode has an effect in a view that is narrower than 1296px and not compact. A wider view
always tiles its columns.

| Mode       | What the sidebar does in a view that is too narrow                              |
| ---------- | ------------------------------------------------------------------------------- |
| `tile`     | The three columns share the width.                                              |
| `overlay`  | The sidebar is above the other columns. A press outside it or Escape closes it. |
| `displace` | The sidebar pushes the other columns, which go partly off the edge.             |

The button in the bar of the list hides and shows the sidebar in each mode.

## Phone mode

This shell uses the **stack** of the Split View. A view narrower than 768px shows one column at
a time: the queues, then the conversations, then one conversation. The bars of the list and of
the detail then have a back button. The "Columns" control does not show, because a compact
view is always a stack. The links and the buttons in the bars are 44px high.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your app
(see [Materials](/getting-started/materials.md)). The sidebar column is a material
(`@material={{true}}`), so it has no bar of its own. A material must not be inside a material. In
the `overlay` mode, the other columns show through it.

The bars of the list and of the detail are materials, and their columns scroll below them. The
scroll edges are `soft`.

## With the router

In an app with a router, the queue and the conversation are routes. Remove the tracked
properties. Make each link a `LinkTo`:

```gts
<LinkTo
  @route="queue.ticket"
  @models={{array this.queue.id ticket.id}}
  class="…"
  {{on "click" (fn view.showColumn "detail")}}
>
  {{ticket.subject}}
</LinkTo>
```

`LinkTo` adds the `active` class and `aria-current="page"` to the link of the current route.
Keep the call of `view.showColumn`, so that a narrow view goes to the next column.

## Accessibility

- The sidebar is a `<nav>` with the name `Queues`. The list is a region with the name
  `Conversations`. The detail is the one `<main>`.
- The subject in the bar of the detail is the one `<h1>`. The other titles are `<h2>`.
- The link of the current queue has `aria-current="page"`. The link of the open conversation
  has `aria-current="true"`.
- The row of the open conversation has a tint. Its small text then has the main colour. Muted text
  on a tint does not have the contrast that WCAG AA requires.
- The initials in the avatar use `bg-primary` and `text-primary-foreground`, for the same
  reason.
- An overlaid sidebar takes focus when the user opens it. Escape closes it, and focus goes
  back.
- The "Columns" control is a group of radio buttons with a name. It is one tab stop, and the
  arrow keys move in it.

## Testing

The test of the shell uses `SplitViewHarness` as a page object. The children of the page object are
a `NavigationBarHarness` for each bar and a `ToggleGroupHarness`. See the Test tab. The test covers
the three columns, the three modes, the stack at 375px, the right-to-left layout and the materials.
