# Message Scroller

A chat scroll container that anchors turns, opens saved transcripts and follows streamed responses.
It loads history without a jump in the view, and jumps to any message.

<Example @name="message-scroller-demo" @title="Message Scroller" />

ui.shadcn.com shows these examples in the Rhea style. To see them as ui.shadcn.com shows them, pick
Rhea in an example's style switcher. The examples use scripted conversations, as upstream's do.
`chat/scripted-chat.ts` ports the parts of `@shadcn/helpers`' `createChat()` and the AI SDK's
`useChat()` that the examples use. Each example shows this file with its source.
`chat/message-animated.gts` ports upstream's `MessageAnimated` row.

## What Makes a Great Streaming Chat Experience

A chat interface was once simple to build. You create an inverted list with an input. You type a
message, and the list adds it at the bottom. When a reply comes in, the list grows and scrolls.

Streaming breaks that model. Messages arrive in chunks, possibly while you read, scroll or look at
something else.

Now the challenge is to keep the reader's place while the conversation changes. If the interface
gets this wrong, it feels jumpy. It pulls people to the bottom, and they lose context. Then they
must find their place again.

In practice, the problem is scroll: when to follow, when to hold, and when to let the reader decide.
A good streaming chat must:

1. **Move only when the reader asked to move.** If someone is reading, do not pull them somewhere
   else. Auto-scroll must never be the default.
2. **Follow only while they are following.** If they are at the live edge, keep the stream in view.
   If they scroll away, leave them there.
3. **Every interaction is a signal.** Scroll is not the only one. When the reader selects text, uses
   the keyboard, opens a link or searches, the interface must stop moving.
4. **Start a new turn near the top of the viewport.** Then the reader can read it from the
   beginning.
5. **Then stream in the answer.** The answer must grow into the screen, not immediately push
   everything away.
6. **Keep part of the previous conversation in context.** The prompt and the reply must stay
   visually connected. Enough of the previous turn must stay visible, so the reader knows where they
   are.
7. **Let new content arrive offscreen.** The conversation can keep streaming without changing
   what the reader is looking at.
8. **Show what is happening out of view.** Show when a response is still streaming, or when new
   messages arrived.
9. **Let the reader return to the latest reply.** A “Jump to latest” action must do this and resume
   following.
10. **Let people jump anywhere in the conversation.** Long threads need message links, search,
    unread markers, and direct navigation.
11. **Reopen where the reader stopped.** A saved conversation must open at the last meaningful turn.
    Often this is the last user message, not the absolute bottom.
12. **Keep the reader’s place when layout changes.** Images load. Markdown expands. Code blocks
    render. Older messages appear above. These changes must not make the reader lose their place.
13. **Handle interruptions and keep the position.** A stop, retry, regeneration, branch or error
    must not move the conversation unexpectedly.
14. **Stay responsive in long threads.** Streaming text, markdown, code, images, and long history
    must still feel responsive.
15. **Be accessible without too many announcements.** Keep the transcript navigable and keep
    keyboard focus. Announce important events at a comfortable pace.

**Never move the reader against their intent.**

## MessageScroller

MessageScroller is a chat transcript scroller built for these behaviors. `MessageScrollerProvider`
owns the scroll state and the behavior of transcript rows. This includes the opening position,
streamed output, new-turn anchoring, prepended history, visibility and scroll controls.
`MessageScroller` (the provider's `s.Root`) is the styled frame that renders inside it.

MessageScroller covers only the scroll viewport. It does not own messages, AI state, transport,
persistence, branching, or model state. Your product code only needs to compose messages, markers,
tools, attachments, and prompt inputs.

It gives you the scroll behavior that chat needs, and does not control the rest of the chat UI. It
stays fast, even in long conversations with rich markdown.

## Installation

```bash
pnpm add @ember-joinery/ember
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add message-scroller
```

It also copies the components that it uses: Button and Icon.

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the components where you use them:

```gts
import { Message, MessageScrollerProvider } from '@ember-joinery/ember'
```

## Usage

```gts
<MessageScrollerProvider as |s|>
  <s.Root>
    <s.Viewport>
      <s.Content>
        {{#each this.messages key="id" as |message|}}
          <s.Item @messageId={{message.id}} @scrollAnchor={{this.isUser message}}>
            <Message …>…</Message>
          </s.Item>
        {{/each}}
      </s.Content>
    </s.Viewport>
    <s.Button />
  </s.Root>
</MessageScrollerProvider>
```

The provider yields its parts, the commands (`s.scrollToMessage`, `s.scrollToEnd`,
`s.scrollToStart`) and the scroll state (`s.scrollable`). Each part matches an upstream component:
for example, `s.Root` is upstream's `MessageScroller`. Each part is also an export of its own
(`MessageScroller`, `MessageScrollerViewport`, `MessageScrollerContent`, `MessageScrollerItem`,
`MessageScrollerButton`). Use them in a component of yours that renders a row or a control. They
find the provider above them in the browser, as `<MessageScrollerConsumer as |s|>` does.

For server rendering and hydration, use the parts the provider yields.
Pass a yielded part to a child component that needs to render it.
You can also pass `s.state` as `@state` to a standalone part or `MessageScrollerConsumer`.

`MessageScroller` fills its parent, so place it inside a height-constrained container.

```gts
<div class="flex h-screen flex-col">
  <MessageScrollerProvider as |s|>
    <s.Root class="flex-1">{{! transcript }}</s.Root>
  </MessageScrollerProvider>
</div>
```

## Composition

```gts
<MessageScrollerProvider as |s|>
  <s.Root>
    <s.Viewport>
      <s.Content>
        <s.Item>
          {{! a message, marker, or row }}
        </s.Item>
        <s.Item />
        <s.Item />
      </s.Content>
    </s.Viewport>
    <s.Button />
  </s.Root>
</MessageScrollerProvider>
```

- **`MessageScrollerProvider`** — the headless root. Owns scroll state and the behavior
  arguments for opening position, auto-scroll, anchoring, scroll commands, and visibility
  tracking.
- **`MessageScroller`** (`s.Root`) — the styled frame. Lays out the viewport, content, and
  controls inside the provider.
- **`MessageScrollerViewport`** (`s.Viewport`) — the scrollable element. Receives native scroll
  events and preserves the visible row when you prepend older messages.
- **`MessageScrollerContent`** (`s.Content`) — the transcript container. Holds the rows and
  provides the live-region defaults for new messages.
- **`MessageScrollerItem`** (`s.Item`) — the transcript row boundary. Wrap every direct child of the
  content in an item. The scroller can then measure it, anchor it, preserve its position, track its
  visibility and jump to it. An item can be a message, marker, typing indicator, separator,
  join/leave event, or "load earlier" row.
- **`MessageScrollerButton`** (`s.Button`) — the scroll control. Scrolls to the start or end of
  the transcript and is inert until there is content in its direction.

## Core Concepts

### Anchoring Turns

A turn is the part of the conversation that starts a new exchange. In a simple AI chat, that is
usually the user's message and the assistant reply that follows.

An anchor is the row that the viewport treats as the start of that turn. Mark that row with
`@scrollAnchor`. When you append a new anchor, the viewport moves it near the top. It keeps a peek
of the previous item above it, so the new turn stays connected to its context.

```gts
{{! This tells the scroller to anchor the user's message for the next turn. }}
<s.Item @messageId={{message.id}} @scrollAnchor={{this.isUser message}} />
```

Scroll anchors do not depend on the message role. You can make any row an anchor. It can be a user
message, system marker, handoff event or another row that starts a meaningful turn.
`MessageScroller` only needs to know which row anchors the viewport.

In the following example, the user's message is the anchor. When you send a new message, the
viewport anchors it near the top. Then it appends the assistant reply below it. To see the
difference, toggle the anchor to the assistant's message.

<Example @name="message-scroller-anchoring" @title="Anchoring Turns" />

### Group Chat

In a group chat, the turn boundary is more specific than "the user message". It is often the
message that asks the model to respond, or a marker like "Marcus joined the chat". Usually, do not
anchor typing indicators and history controls.

Anchoring does not depend on the role, so you can anchor a marker as you anchor a message.

```gts
<s.Item @messageId="marcus-joined" @scrollAnchor={{true}}>
  <Marker @variant="separator" as |m|>
    <m.Content>Marcus joined the chat</m.Content>
  </Marker>
</s.Item>
```

<Example @name="message-scroller-group-chat" @title="Group Chat" />

### Keeping Context Visible

When a new turn starts, it must still feel like part of the same continuous thread.
`@scrollPreviousItemPeek` keeps a slice of the previous item visible above the anchor. So the reader
keeps their context, and the conversation does not seem to restart on a blank page.

```gts
{{! Keep 64px of the previous turn visible above the newly anchored row. }}
<MessageScrollerProvider @scrollPreviousItemPeek={{64}} as |s|>
  <s.Root>{{! anchored turns }}</s.Root>
</MessageScrollerProvider>
```

Adjust the peek amount in the example below to see how it affects the conversation.

<Example @name="message-scroller-previous-context" @title="Keeping Context Visible" />

### Following the Live Edge

When the reader is at the live edge, `@autoScroll` keeps streamed replies in view as they grow. This
applies when the reader stays at the edge and when they return to it. A scroll away from the live
edge releases the view. The wheel, touch, the keyboard scroll keys and a drag of the scrollbar all
do this. An explicit message jump releases it too. New chunks can then arrive without moving the
reader.

`@autoScroll` works with turn anchoring. When a new turn anchors near the top, the view does not
move. The reply streams into the space below it. When the reply fills the viewport, the reader is
back at the live edge. Then follow-output controls the view, not the anchor.

```gts
<MessageScrollerProvider @autoScroll={{true}} as |s|>
  <s.Root>{{! streamed turns }}</s.Root>
</MessageScrollerProvider>
```

<Example @name="message-scroller-streaming" @title="Following the Live Edge" />

With `@autoScroll` on, a call to `scrollToEnd` or a press on the button turns follow-output on
again. So a reader who scrolled away can return to the live edge and follow again. While this
programmatic scroll to the latest message runs, the root and viewport have `data-autoscrolling`. Use
it to apply styles only during the transition.

### Opening Saved Threads

It can seem correct to reopen a saved thread at the absolute end of the transcript. But this often
puts the reader into the conversation without enough context. A better default is `"last-anchor"`.
It shows the last meaningful turn, such as the user's latest message, with the reply below it.

That gives the reader an immediate place in the thread. They can see what they asked and where the
answer starts. They can continue from there, and do not have to reconstruct the conversation from
the bottom edge.

```gts
<MessageScrollerProvider @defaultScrollPosition="last-anchor" as |s|>
  <s.Root>{{! transcript }}</s.Root>
</MessageScrollerProvider>
```

<Example @name="message-scroller-opening-position" @title="Opening Saved Threads" />

`"last-anchor"` uses `@scrollAnchor`, not the message role. If no anchor exists, or the last
anchored turn already fits in the viewport, it falls back to `"end"`.

Use `"start"` to resume at the beginning of a conversation. Use `"end"` when the thread must open at
the absolute latest message.

### Avoiding a Flash on Reload

A scroll container always opens at the top. HTML has no way to set `scrollTop`, so a
server-rendered transcript shows the oldest messages first. After JavaScript runs,
`@defaultScrollPosition` moves the view, and you see a jump.

When `@defaultScrollPosition` is `"end"` or `"last-anchor"`, the viewport has `data-pending-scroll`
until the scroller applies that position. The styled viewport stays hidden while the attribute is
present, so you see the frame instead of the jump. `"start"` does not need this.

If you want `"end"` visible on first paint, add an inline script right after the viewport. Give the
viewport an `id`. In the script, scroll the viewport to the bottom. Then remove
`data-pending-scroll`:

```html
<script>
  ;(function () {
    var viewport = document.getElementById('messages')
    if (!viewport) {
      return
    }
    viewport.scrollTop = viewport.scrollHeight
    viewport.removeAttribute('data-pending-scroll')
  })()
</script>
```

Put the script in your page's server-rendered HTML, not in the scroller. It only works for
`"end"`, and only when the messages are already in the HTML. If you use a Content Security
Policy, give it a `nonce`.

Do not use this script with `"last-anchor"`. Skip it when messages load on the client.

### Loading Earlier Messages

When earlier messages load, the conversation that the reader looks at must not move. When you
prepend older rows above the current transcript, the viewport keeps the visible row in place. The
reader stays in the same place while history loads above them.

The viewport's `@preserveScrollOnPrepend` turns this on by default.

<Example @name="message-scroller-load-history" @title="Loading Earlier Messages" />

Use stable `@messageId` values for message rows. Then the scroller has a specific row to keep in
place. It does not have to guess from the pixel that is at the viewport edge.

### Animating New Messages

You can animate a row directly. Keep `@messageId` and `@scrollAnchor` on it. Use transform and
opacity for the entrance. Upstream wraps its item with motion. Here, the example's row plays the
same keyframes with the Web Animations API (`element.animate()`). It does this in a modifier on its
`MessageScrollerItem`.

A common chat pattern animates the user's message when the user sends it. Then the assistant reply
streams into a regular row below it. Start the user row below its final position, so it seems to
rise from the viewport's live edge.

<Example @name="message-scroller-animation" @title="Animating New Messages" />

Do not animate height, margin or padding for a row entrance. These changes can interfere with the
scroller's positioning work. If the reader prefers reduced motion, skip the entrance animation. Keep
the scroll behavior the same.

### Jumping to Messages

Search results, permalinks, outline items, and toolbar buttons often need to drive the transcript
from outside the message list. Use the commands that the provider yields for these controls. The
commands come from `MessageScrollerProvider`, so they work in any component inside the provider.
This includes controls that render outside the `MessageScroller` frame.

```gts
<MessageScrollerProvider as |s|>
  <Button {{on "click" (fn s.scrollToMessage "intro" (hash behavior="smooth"))}}>Back to the start</Button>
  {{! s.scrollToEnd, s.scrollToStart }}
</MessageScrollerProvider>
```

<Example @name="message-scroller-commands" @title="Jumping to Messages" />

`scrollToMessage` targets the `@messageId` on an item, so an addressable row must have a stable id.
`scrollToMessage` returns `false` when the target is not mounted and it cannot queue the target.

`scrollToMessage` can queue a target before items exist. This covers client-resolved permalinks
while the transcript mounts. After the rows mount, a missing id returns `false`, and no guessed
retry loop starts. A `true` result means that the scroll ran or is in the queue. It does not mean
that the row is already in view.

### Tracking the Reader's Position

Use `s.Visibility` (upstream's `useMessageScrollerVisibility`) to track the reader's position in
the conversation. A common example is a table-of-contents or a jump menu that highlights the
current anchored turn.

```gts
<s.Visibility as |visibility|>
  {{visibility.currentAnchorId}}
  {{visibility.visibleMessageIds}}
</s.Visibility>
```

<Example @name="message-scroller-visibility" @title="Tracking the Reader's Position" />

`currentAnchorId` answers "where am I": it reports the current anchored turn. It stays set after
that anchor scrolls above the viewport. `visibleMessageIds` answers "what is on screen", in document
order.

Visibility tracking has a cost only when you use it. It runs only while you render an
`s.Visibility`. A row needs a `@messageId` to take part.

### Reading Scroll State

Use `s.scrollable` (upstream's `useMessageScrollerScrollable`) when you need scroll state in a
template or in JavaScript. Examples are a status indicator or a custom "jump to latest" control. It
reports the edges that the viewport can still scroll toward. The negation (`!start` / `!end`) means
"at the start/end". `start || end` means "scrollable at all". To style the scroller itself, prefer
the `data-scrollable` attribute.

```gts
{{#if s.scrollable.end}}New messages below{{/if}}
```

<Example @name="message-scroller-scrollable" @title="Reading Scroll State" />

## Performance

`MessageScroller` is a port of upstream's. Upstream benchmarks its scroller against large
transcripts with markdown and composed message rows.

Its performance goal is to keep the scroll hot path out of the templates. A scroll event does not
re-render transcript rows or force a layout. The browser avoids as much off-screen paint work as it
can.

The scroller tracks scroll position, anchoring and follow-output imperatively. It mirrors them onto
the root and viewport through `data-*` attributes. So a scroll or a stream does not re-render
transcript rows. Only two values are tracked. One is `s.scrollable`, which changes when the view
reaches or leaves an edge. The other is `s.Visibility`'s state.

The styled `MessageScrollerItem` also ships with `content-visibility: auto` and
`contain-intrinsic-size`. Rows stay in the DOM for selection, copy, find-in-page, server rendering,
and assistive tech. But the browser can skip the rendering work for rows far outside the viewport.

Visibility tracking has a cost only when you use it. A jump menu or active turn indicator costs
nothing until you render an `s.Visibility`.

This works well for the expected range of a chat transcript: hundreds to low thousands of turns.
This includes messages with markdown and composed components.

## Virtualization

By design, the primitive has no virtualization. `MessageScroller` renders real DOM rows, and it
stays fast far into the thousands of turns (see [Performance](#performance)). So most transcripts
never need virtualization.

When a transcript is large enough to need virtualization, use the viewport as the scroll element.
Let the virtualizer own the rows. Give `s.Content` the virtualizer's sized box (`class="block
min-h-full"`, as upstream's TanStack Virtual example does). Render only the rows that it asks
for, and place each one absolutely.

## Accessibility

`MessageScroller` keeps the scroll container keyboard reachable and the transcript announceable
without forcing a specific message UI.

The viewport is a labelled, keyboard-focusable scroll region by default. It uses
`role="region"`, `aria-label="Messages"` (`@label`), and `tabindex="0"`, so keyboard users can
focus the transcript and scroll it directly.

The content marks the transcript as a live region with `role="log"` and
`aria-relevant="additions"`. Assistive technology can announce new rows. It does not have to
announce streamed text mutations token by token.

```gts
<s.Content aria-busy={{if this.isStreaming "true" "false"}}>
  {{! messages }}
</s.Content>
```

To make announcements wait for the completed message row, pass `aria-busy` while a turn streams.

The button renders a real button. When there is nothing to scroll toward, it sets `inert`, uses
`tabindex="-1"`, and exposes `data-active="false"`. So an inactive scroll control does not add a
focus stop. Its label is `@label`, "Scroll to end" (or "Scroll to start") by default.

## Unstyled

The behavior in `MessageScroller` comes from `@ember-joinery/primitives/message-scroller`, as
upstream's comes from `@shadcn/react`. To use it directly with your own markup and styles, see
[Message Scroller](/primitives/message-scroller.md) under Primitives.

## API Reference

### MessageScrollerProvider

The headless root. It owns scroll state and the behavior arguments, and yields them to the parts
and the controls inside it. It renders no DOM of its own.

| Argument                  | Type                                | Default | What it does                                                                                                                                                                                                          |
| ------------------------- | ----------------------------------- | ------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `@autoScroll`             | `boolean`                           | `false` | Follow new content only while the reader is already at the live edge. Wheel, touch, keyboard scroll, and explicit jumps release it.                                                                                   |
| `@defaultScrollPosition`  | `"start" \| "end" \| "last-anchor"` | `"end"` | Opening position on the first render with rows, applied once. `"last-anchor"` opens at the last `@scrollAnchor` row. It falls back to `"end"` when the turn fits or no anchor exists. See Avoiding a Flash on Reload. |
| `@scrollEdgeThreshold`    | `number`                            | `8`     | Distance from either edge that still counts as being at the start or end. Controls state attributes and scroll button visibility.                                                                                     |
| `@scrollMargin`           | `number`                            | `0`     | Margin applied to the aligned edge for `scrollToMessage`, visibility, and programmatic targets.                                                                                                                       |
| `@scrollPreviousItemPeek` | `number`                            | `64`    | Extra margin added to `@scrollMargin` when the scroller positions a newly appended `@scrollAnchor` item. It keeps part of the previous item visible.                                                                  |

It yields the parts `s.Root`, `s.Viewport`, `s.Content`, `s.Item`, `s.Button` and `s.Visibility`. It
yields the commands `s.scrollToMessage(messageId, options?)`, `s.scrollToEnd(options?)` and
`s.scrollToStart(options?)`. It also yields `s.scrollable` (`{ start, end }`) and `s.state`, the
scroller itself.

All commands return `false` when the scroller cannot apply the command. `scrollToStart` and
`scrollToEnd` return `false` only when the viewport is not rendered yet. `scrollToMessage` returns
`false` when the target is not mounted and it cannot queue the target. Their options:

| Option         | Type                                              | Default                        | What it does                                         |
| -------------- | ------------------------------------------------- | ------------------------------ | ---------------------------------------------------- |
| `align`        | `"start"` \| `"center"` \| `"end"` \| `"nearest"` | `"start"`                      | How a message target aligns in the viewport.         |
| `behavior`     | `ScrollBehavior`                                  | `"auto"`                       | Native scroll behavior for the command.              |
| `scrollMargin` | `number`                                          | the provider's `@scrollMargin` | Margin applied to the aligned edge for this command. |

### MessageScroller

The frame and layout container (`s.Root`). It fills its parent, so use it inside a
height-constrained layout, within a `MessageScrollerProvider`. It takes `@as` and `@name`, for
`MessageScrollerHarness`.

### MessageScrollerViewport

The scrollable viewport (`s.Viewport`).

| Argument                   | Type      | Default      | What it does                                                              |
| -------------------------- | --------- | ------------ | ------------------------------------------------------------------------- |
| `@preserveScrollOnPrepend` | `boolean` | `true`       | Keep the first visible message item stable when older rows are prepended. |
| `@label`                   | `string`  | `"Messages"` | Accessible name for the scrollable chat transcript.                       |
| `@as`                      | tag name  | `div`        | The tag to render.                                                        |

A `role`, `aria-label` or `tabindex` of your own overrides its defaults.

### MessageScrollerContent

The transcript content element (`s.Content`). Every direct child must be an item.

| Argument       | Type     | Default | What it does                                                            |
| -------------- | -------- | ------- | ----------------------------------------------------------------------- |
| `@spacerClass` | `string` |         | Class name for the internal spacer used to make room for anchored rows. |
| `@as`          | tag name | `div`   | The tag to render.                                                      |

It is `role="log"` and `aria-relevant="additions"`. If necessary, give it `aria-busy` while a turn
streams.

### MessageScrollerItem

One transcript row (`s.Item`): a message, marker, typing row, separator, or load-more row.

| Argument        | Type      | Default | What it does                                                                   |
| --------------- | --------- | ------- | ------------------------------------------------------------------------------ |
| `@messageId`    | `string`  |         | Stable row id used by `scrollToMessage`, visibility, and prepend preservation. |
| `@scrollAnchor` | `boolean` | `false` | Marks this row as a turn boundary that can anchor newly appended turns.        |
| `@as`           | tag name  | `div`   | The tag to render.                                                             |

### MessageScrollerButton

A [Button](/components/button.md) that scrolls to the start or end of the transcript (`s.Button`).
It is inert and out of the tab order when there is nothing to scroll toward.

| Argument     | Type               | Default                                    | What it does                                                            |
| ------------ | ------------------ | ------------------------------------------ | ----------------------------------------------------------------------- |
| `@direction` | `"start" \| "end"` | `"end"`                                    | Transcript edge the button scrolls toward.                              |
| `@behavior`  | `ScrollBehavior`   | `"smooth"`                                 | Native scroll behavior used when the button scrolls to its target edge. |
| `@variant`   | `Button` variant   | `"secondary"`                              | The button variant.                                                     |
| `@size`      | `Button` size      | `"icon-sm"`                                | The button size.                                                        |
| `@label`     | `string`           | `"Scroll to end"` (or `"Scroll to start"`) | Its accessible name, without a block.                                   |
| `@name`      | `string`           |                                            | Its name, for `ButtonHarness`.                                          |
| `@as`        | tag name           | `button`                                   | The tag to render, as Button's `@as`.                                   |

Without a block, it shows an arrow (pointing up for `start`) and its label for assistive
technology. A click listener of your own runs first. A call to `event.preventDefault()` in it stops
the scroll, as upstream's `onClick` does. The button keeps a `tabindex` of your own while it is
active.

### MessageScrollerVisibility

While it renders, `s.Visibility` yields the reader's position. `currentAnchorId` is the current
anchored turn, from the last `@scrollAnchor` item at or above the reading line. `visibleMessageIds`
lists the message ids that intersect the viewport, in document order. Filter `visibleMessageIds`
when you need a narrower outline, such as user messages, anchored turns, or search hits.

### Data attributes

| Part     | `class`                                         | `data-slot`                 | Data attributes                                                 |
| -------- | ----------------------------------------------- | --------------------------- | --------------------------------------------------------------- |
| Root     | `jn-message-scroller`, `group/message-scroller` | `message-scroller`          | `data-scrollable`, `data-autoscrolling`, `data-pending-scroll`  |
| Viewport | `jn-message-scroller-viewport`                  | `message-scroller-viewport` | `data-scrollable`, `data-autoscrolling`, `data-pending-scroll`  |
| Content  | `jn-message-scroller-content`                   | `message-scroller-content`  |                                                                 |
| Item     | `jn-message-scroller-item`                      | `message-scroller-item`     | `data-message-id`, `data-scroll-anchor` (`"true"` \| `"false"`) |
| Button   | a Button's, and `jn-message-scroller-button`    | `message-scroller-button`   | `data-direction`, `data-active` (`"true"` \| `"false"`)         |

`data-scrollable` is `"start"`, `"end"`, `"start end"` or absent (query one value with
`[data-scrollable~="end"]`). `data-autoscrolling` is present while the viewport scrolls itself to
the latest message. `data-pending-scroll` is present until the scroller applies or skips the opening
position (`"end"` or `"last-anchor"`). It skips the position for an empty transcript. The harness
finds the root by `data-test-jn="message-scroller"`. It finds the parts by `data-test-jn-part`:
`viewport`, `content`, `item` (with `data-test-jn-value`, its `@messageId`) and `button` (its
direction).

## Keyboard interactions

| Key                                         | What it does                                                                           |
| ------------------------------------------- | -------------------------------------------------------------------------------------- |
| Tab                                         | Moves focus to the viewport, then into the transcript, then to an active scroll button |
| ArrowUp, ArrowDown, PageUp, PageDown, Space | Scroll the focused viewport, as the browser does, and release following                |
| Home, End                                   | Scroll to the start or the end, and release following                                  |
| Enter, Space (on the button)                | Scroll to its edge; with `@autoScroll`, following the end again                        |

## Testing

`MessageScrollerHarness` from `@ember-joinery/test-support` drives a `<MessageScroller>`
(`s.Root @name="chat"`). Its actions scroll as a reader does, and wait for the scroller to
settle:

```ts
import { MessageScrollerHarness } from '@ember-joinery/test-support'

const chat = new MessageScrollerHarness('chat')
await chat.read('isAtEnd').should.be.true()
await chat.scrollBy(-200) // the reader scrolls up: following lets go
await chat.read('isButtonActive').should.be.true()
await chat.clickButton() // jump to latest
await chat.read('itemTop', 'turn-3').should.equal(64)
```

| `MessageScrollerHarness`                            | What it is                                                                |
| --------------------------------------------------- | ------------------------------------------------------------------------- |
| `viewport`, `content`, `label`                      | The viewport and the content; the viewport's accessible name              |
| `items`, `messageIds`, `anchorIds`, `item(id)`      | The rows, their `@messageId`s, the anchored ones, and one row             |
| `scrollTop`, `maxScrollTop`, `isAtStart`, `isAtEnd` | Where it is scrolled to, and how far it can go                            |
| `scrollable`, `canScrollToStart`, `canScrollToEnd`  | The edges it says it can scroll toward (`data-scrollable`)                |
| `isPendingScroll`, `isAutoscrolling`                | Its `data-pending-scroll` and `data-autoscrolling`                        |
| `itemTop(id)`, `isItemVisible(id)`, `visibleIds`    | Where a row is below the viewport's top, in CSS pixels; which rows show   |
| `button(direction)`, `isButtonActive(direction)`    | A scroll button, and whether it can be used (active, not inert, tabbable) |
| `clickButton(direction)`                            | Presses it and waits for the scroll                                       |
| `scrollTo(top)`, `scrollBy(delta)`                  | Scroll as a reader's wheel does                                           |
| `pressKey(key)`, `focus()`                          | A scroll key in the viewport, scrolling it as the browser would; focus it |
| `settle()`                                          | Waits for its frames, a smooth scroll and the observers' reports          |

## Upstream

shadcn/ui's [Message Scroller](https://ui.shadcn.com/docs/components/radix/message-scroller), from
`apps/v4/registry/bases/radix/ui/message-scroller.tsx` and `packages/react/src/message-scroller`
at shadcn-ui/ui@8ab2771, shown in the Rhea style.
