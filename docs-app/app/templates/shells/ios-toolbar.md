# iOS toolbar

A phone mail app with a toolbar at the bottom: actions with icons, and a search field.

<Example @name="ios-toolbar" @title="ios-toolbar" @block={{true}} @blockHeight={{760}} />

The shell is an [App Shell](/components/app-shell.md) in its fullscreen mode. Its content is a
[Navigation Stack](/components/navigation-stack.md) of two levels with a
[Navigation Bar](/components/navigation-bar.md): the inbox, and one message. Its footer holds a
[Toolbar](/components/toolbar.md). With the inbox, the toolbar has a filter, a button for a new
message and a search [Input](/components/input.md). With a message, it has the actions of the
message as [Buttons](/components/button.md) with icons. Each message of the list is an
[Item](/components/item.md), and the sender has an [Avatar](/components/avatar.md).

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

The shell avoids the safe areas of the device (`--jn-safe-top` and the others). These values are 0
until the page covers the full screen. To make the page cover the full screen, add
`viewport-fit=cover` to the viewport `<meta>` of your app. That is the work of the app, not of the
shell.

## Files

| File                           | What it is                                                         |
| ------------------------------ | ------------------------------------------------------------------ |
| `ios-toolbar.gts`              | The page: the shell, the stack, the bar, the footer, and the state |
| `ios-toolbar/inbox-list.gts`   | The first screen: a row for each message                           |
| `ios-toolbar/message-view.gts` | The second screen: one message                                     |
| `ios-toolbar/bottom-bar.gts`   | `BottomBar`: the toolbar of the footer, for the two screens        |
| `ios-toolbar/data.ts`          | The sample data: the messages                                      |

The page keeps the messages and the message that shows in tracked properties. It also keeps the text
of the search field and the filter there. Archive and Delete take the message out of the list and go
back.

The footer is the shell's `Footer` with `@scrollEdge="soft"`. It is the material, so the
`Toolbar` in it has no surface of its own. The search field is the last control of its toolbar. A
text field uses the arrow keys itself, so the other controls must be before it.

## Phone mode

The shell is the phone mode: it has one layout, the layout of a phone. On a window wider than
30rem, the same layout is a centred column 30rem wide. The column has a border at each side. The
toolbar stays at the bottom of the screen, above the home indicator (`--jn-safe-bottom`). Each
control of the toolbar is 44px high, and each action with an icon is 44px wide. A message pushes its
screen, and Back returns to the inbox.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your
app (see [Materials](/getting-started/materials.md)). The navigation bar and the footer are
materials. The shell is fullscreen, so the content scrolls under the two of them. The two bars have
a soft scroll edge. The messages are content: they stay opaque.

## With the router

In an app with a router, the message is a nested route. Give the stack `@root` in place of
`@depth` and `@onBack`. Render each screen in a leaf route:

```gts
// app/templates/inbox.gts
<shell.Main>
  <NavigationStack @root="inbox" as |stack|>
    <NavigationBar as |bar|>
      <bar.Leading><stack.BackButton @label="Inbox" class="h-11" /></bar.Leading>
      <bar.Title>{{this.title}}</bar.Title>
    </NavigationBar>
    {{outlet}}
  </NavigationStack>
</shell.Main>
<shell.Footer @scrollEdge="soft">
  <BottomBar @reading={{this.isMessageRoute}} />
</shell.Footer>
```

A row is then a `LinkTo` with the `asItem` modifier (see [Item](/components/item.md)):
`<LinkTo @route="inbox.message" @model={{message.id}} {{asItem}}>`. Read `isMessageRoute` from
`router.currentRouteName`.

## Accessibility

- The shell has one `<main>` and one `<h1>`: the `Title` of the navigation bar. The large title
  is a visual copy, with `aria-hidden`.
- The first element is the link `Skip to main content`.
- The `<main>` scrolls, so it is in the tab order and the arrow keys scroll it.
- After a push or a pop, the content starts at its top and focus goes to the `<main>`. The
  control that had focus is not there after the change.
- The toolbar is a `role="toolbar"` with a name: `Mailbox` or `Message`. It has one tab stop,
  and the arrow keys move between its controls.
- Each button with only an icon has a name. `Unread only` is a toggle with `aria-pressed`.
- An unread message has a dot, and the text `Unread` for assistive technology.
- The initials in the avatar use `bg-primary` and `text-primary-foreground`. They then have
  the contrast that WCAG AA requires. The default colours of the Avatar fallback do not have this
  contrast.
- The icons of Reply and Forward point the other way where the text runs right to left.

## Testing

The test of the shell uses `AppShellHarness` as a page object. The children of the page object are
`NavigationStackHarness`, `NavigationBarHarness`, `ToolbarHarness` and `InputHarness`. The test also
uses `ItemHarness` for the messages. See the Test tab.
