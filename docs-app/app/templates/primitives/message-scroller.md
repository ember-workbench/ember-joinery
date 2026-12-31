# Message Scroller

A chat transcript's scroll container, headless. It anchors turns, opens saved transcripts and
follows streamed responses. It loads history without a jump, and it jumps to any message. It is
`@shadcn/react`'s `MessageScroller`, which shadcn's [Message
Scroller](/components/message-scroller.md) wraps. It owns all of the scroll behaviour, with no
styles of its own.

<Example @name="message-scroller-headless" @title="A transcript with markup of your own" />

## Usage

```gts
import { MessageScrollerProvider } from '@ember-joinery/primitives/message-scroller'

<template>
  <MessageScrollerProvider @autoScroll={{true}} as |s|>
    <s.Root class="relative flex flex-1 flex-col overflow-hidden">
      <s.Viewport class="flex flex-1 flex-col overflow-y-auto">
        <s.Content class="flex flex-col gap-4 p-6">
          {{#each this.messages key="id" as |message|}}
            <s.Item @messageId={{message.id}} @scrollAnchor={{this.isUser message}}>
              {{! your message UI }}
            </s.Item>
          {{/each}}
        </s.Content>
      </s.Viewport>
      <s.Button class="absolute bottom-2 left-1/2 inert:opacity-0">Jump to latest</s.Button>
    </s.Root>
  </MessageScrollerProvider>
</template>
```

The parts are also components of their own (`MessageScrollerRoot`, `MessageScrollerViewport`,
`MessageScrollerContent`, `MessageScrollerItem`, `MessageScrollerButton`,
`MessageScrollerVisibility`). In the browser, standalone parts can find the provider through the DOM.
`<MessageScrollerConsumer as |s|>` gives a nested component access to that provider's API.

For server rendering and hydration, use the yielded parts, such as `<s.Item>`.
Pass a yielded part to a child component that needs to render it.
You can also pass `s.state` as `@state` to a standalone part or `MessageScrollerConsumer`.

| Styled component          | Unstyled part                                                           |
| ------------------------- | ----------------------------------------------------------------------- |
| `MessageScrollerProvider` | `MessageScrollerProvider` (from the primitives)                         |
| `MessageScroller`         | `MessageScrollerRoot`                                                   |
| `MessageScrollerViewport` | `MessageScrollerViewport`                                               |
| `MessageScrollerContent`  | `MessageScrollerContent`                                                |
| `MessageScrollerItem`     | `MessageScrollerItem`                                                   |
| `MessageScrollerButton`   | `MessageScrollerButton`, or `messageScrollerButton` on your own element |

### Avoiding a flash on reload

When `@defaultScrollPosition` is `"end"` or `"last-anchor"`, the viewport (and the root) has
`data-pending-scroll` until the scroller applies that position. Hide the viewport while it is
set, with `visibility: hidden`. Then its layout still exists for the opening scroll. Scope the
rule to the viewport, so you do not hide the root:

```css
#messages[data-pending-scroll] {
  visibility: hidden;
}
```

### The button

`MessageScrollerButton` is a `<button>` (`@as` for another tag). Without a block, it shows its
`@label`, "Scroll to end" (or "Scroll to start"). While there is nothing to scroll toward, it is
`inert`, out of the tab order and `data-active="false"`. Style that state with `inert:` or
`[data-active=false]`. A `tabindex` of your own comes back while it is active.

A click listener of yours that comes before it (`{{on "click"}}` on the button) runs first. It
can stop the scroll with `event.preventDefault()`. Give the `messageScrollerButton` modifier the
scroller (`s.state`), and it makes your own element the button:
`<Button {{messageScrollerButton scroller=s.state}}>`. That is how the styled button renders
Joinery's Button.

### In a scaled ancestor

Upstream measures the rows on screen (`getBoundingClientRect()`) and scrolls in CSS pixels. Thus
a scroller inside a `transform: scale()` lands in the wrong place. Joinery's scroller uses the
viewport's scale to turn each measurement back into CSS pixels. Thus it lands where it would
with no scale.

## API

| Part                               | Arguments                                                                                                   |
| ---------------------------------- | ----------------------------------------------------------------------------------------------------------- |
| `<MessageScrollerProvider>`        | `@autoScroll`, `@defaultScrollPosition`, `@scrollEdgeThreshold`, `@scrollMargin`, `@scrollPreviousItemPeek` |
| `<s.Root>`                         | `@as`, `@name`                                                                                              |
| `<s.Viewport>`                     | `@preserveScrollOnPrepend` (`true`), `@label` (`Messages`), `@as`                                           |
| `<s.Content>`                      | `@spacerClass`, `@as`                                                                                       |
| `<s.Item>`                         | `@messageId`, `@scrollAnchor`, `@as`                                                                        |
| `<s.Button>`                       | `@direction` (`end`), `@behavior` (`smooth`), `@label`, `@as`                                               |
| `<s.Visibility as \|visibility\|>` | yields `currentAnchorId` and `visibleMessageIds`                                                            |

The provider also yields `s.scrollToMessage`, `s.scrollToEnd`, `s.scrollToStart`, `s.scrollable`
and `s.state`. The [component's page](/components/message-scroller.md#api-reference) describes
each, and the data attributes. `MessageScrollerState` is the engine that the parts register
with. From JavaScript, `s.state.observeVisibility()` starts to track the reader's place. It
stops when you call the function that it returns.

## Testing

`MessageScrollerHarness` drives it, as on [Message Scroller's page](/components/message-scroller.md#testing).
