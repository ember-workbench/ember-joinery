# Web chat

A chat workspace: the conversations, one conversation, and its details.

<Example @name="web-chat" @title="web-chat" @block={{true}} @blockHeight={{800}} />

The shell is a fullscreen [App Shell](/components/app-shell.md). The sidebar region lists the
channels and the direct messages. The content is an [Inspector](/components/inspector.md). Its
content is one conversation: a bar with the name, a
[Message Scroller](/components/message-scroller.md) and a composer (an
[Input Group](/components/input-group.md)). The scroller has a [Message](/components/message.md) and
a [Bubble](/components/bubble.md) for each message. The pane of the inspector shows the topic and
the members.

On a phone, a [Tab Bar](/components/tab-bar.md) and a
[Navigation Stack](/components/navigation-stack.md) replace the sidebar. Pick 375 to see the shell
on a phone. Press Glass to see the shell as glass.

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

| File                        | What it is                                                             |
| --------------------------- | ---------------------------------------------------------------------- |
| `web-chat.gts`              | The page: the shell, the two layouts, the tabs, and the messages       |
| `web-chat/channel-list.gts` | `ChannelList`: the links to the channels and the direct messages       |
| `web-chat/conversation.gts` | `Conversation`: the bar, the messages, the composer and the inspector  |
| `web-chat/tab-screens.gts`  | `TabScreens`: the Mentions, Search and You screens of the phone layout |
| `web-chat/data.ts`          | The sample data: the conversations, the messages and the mentions      |

The page keeps the current conversation and the messages of each conversation in tracked
properties. `send` adds the text of the composer to the end of the current conversation. The
scroller has `@autoScroll={{true}}`, so it follows new messages while the reader is at the end.

The example has `@cookieName={{false}}` on the `Inspector`, so the previews in the guide do not
share their state. Remove it in an app. The inspector then keeps its state in a cookie.

## Phone mode

This shell uses the **tab bar and stack** mode. Below 768px the page renders no sidebar. A `TabBar`
in the shell's footer holds four tabs: Chats, Mentions, Search and You. The Chats tab is a stack
with two levels. The first level is the list of conversations under a
[Navigation Bar](/components/navigation-bar.md). The second level is one conversation.

The bar of the conversation holds the back button of the `NavigationStack`. The Mentions tab has a
badge with the number of mentions. The inspector is narrower than 640px there, so its pane is a
sheet from the bottom. The page reads the width with `matchMedia` on the window that it renders in.
Thus the page also works in a frame. The rows, the back button and the triggers are 44px high.

The stack uses `@depth` and `@onBack`, and `@edgeSwipe={{false}}`. An app with routes removes
these three arguments and gives `@root`.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your app
(see [Materials](/getting-started/materials.md)). This shell has no shell header: the bar of the
conversation is the material (`class="jn-material"` with `data-material="bar"`). It is over the top
of the scroller. The content of the scroller has padding at the top, so the messages scroll under
the bar.

The bar avoids the top safe area (`--jn-safe-top`). The sidebar region and the pane of the inspector
are materials too. On a phone, the tab bar is the material of the footer.

## With the router

In an app with a router, each conversation is a route. Remove `channel`, `tab`, `depth` and
their actions. Put `{{outlet}}` in the place of `Conversation`. Make each link a `LinkTo`:

```gts
<LinkTo @route="chats.channel" @model={{channel.id}} class="…">
  <Icon @icon={{Hash}} class="size-4" />
  <span class="flex-1 truncate">{{channel.name}}</span>
</LinkTo>

<TabBar as |bar|>
  <LinkTo @route="chats" {{bar.item}}><Icon @icon={{MessagesSquare}} /><span>Chats</span></LinkTo>
</TabBar>

<NavigationStack @root="chats" as |stack|>{{outlet}}</NavigationStack>
```

`LinkTo` sets `aria-current="page"` on the link of the current route. It also sets the `active`
class, and the tab bar shows that link as the current item.

## Accessibility

- The shell has one `<main>` and one `<h1>`. The heading is the name of the conversation. On the
  first screen of a phone's tab, it is the title of the navigation bar.
- The sidebar region is a navigation landmark with the name `Chats`. It holds two lists with
  names: `Channels` and `Direct messages`.
- The first element is the link `Skip to main content`.
- The link of the current conversation has `aria-current="page"`. An unread count has the
  hidden text `unread`.
- The messages are in a region with a name (`Messages in general`). The region is in the tab order,
  so the keyboard can scroll it. The list of messages has `role="log"`, so assistive
  technology announces each new message politely.
- The field of the composer and its Send button have an `aria-label`.
- The pane is an `<aside>` with the name `Conversation details`. In the phone layout it is a
  modal dialog with the same name.
- The initials in the avatars use `bg-primary` and `text-primary-foreground`. They then have
  the contrast that WCAG AA requires. The default colours of the Avatar fallback do not have this
  contrast.

## Testing

The test of the shell uses `AppShellHarness` as a page object. The children of the page object are
`InspectorHarness`, `MessageScrollerHarness`, `InputGroupHarness`, `TabBarHarness`,
`NavigationStackHarness` and `NavigationBarHarness`. The test also uses `MessageHarness`. See the
Test tab.
