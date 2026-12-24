# Bubble

Shows conversational content in a message bubble. It supports variants, alignment, grouping,
reactions, and collapsible content.

<Example @name="bubble-demo" @title="Bubble" />

The `Bubble` component shows framed conversational content. Use it for chat text, short
structured output, quoted replies, suggestions, and reactions.

For full-featured chat interfaces, use the [`Message`](/components/message.md) component.
By design, `Bubble` covers only the bubble surface. Place avatars, names, timestamps,
metadata, and message-level actions in [`Message`](/components/message.md).

ui.shadcn.com shows these examples in the Rhea style. To see them as ui.shadcn.com shows them,
pick Rhea in an example's style switcher.

## Installation

```bash
pnpm add @ember-joinery/ember
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add bubble
```

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the components where you use them:

```gts
import { Bubble, BubbleGroup } from '@ember-joinery/ember'
```

## Usage

```gts
<Bubble as |b|>
  <b.Content>
    I checked the registry output and removed the stale route.
  </b.Content>
  <b.Reactions role="img" aria-label="Reaction: thumbs up">
    <span>👍</span>
  </b.Reactions>
</Bubble>
```

## Composition

Use the following composition to build a bubble:

```text
Bubble
├── b.Content
└── b.Reactions
```

Use `BubbleGroup` to group consecutive bubbles from the same sender:

```text
BubbleGroup
├── Bubble
│   └── b.Content
└── Bubble
    └── b.Content
```

## Features

- Seven visual variants, from a strong primary bubble to unframed ghost content
- Start and end alignment for sender and receiver bubbles
- Reactions that anchor to the bubble edge with configurable side and alignment
- Bubbles size to their content, up to 80% of the container width
- Content as a link or a button, through `@as` or the `content` modifier
- Customizable styling through `class` on every part

## Variants

Use `@variant` to change the visual treatment of the bubble.

<Example @name="bubble-variants" @title="Variants" />

| `@variant`    | Description                                            |
| ------------- | ------------------------------------------------------ |
| `default`     | A strong primary bubble, usually for the current user. |
| `secondary`   | The standard neutral bubble for conversation content.  |
| `muted`       | A lower-emphasis bubble for quiet supporting content.  |
| `tinted`      | A subtle primary-tinted bubble.                        |
| `outline`     | A bordered bubble for secondary or rich content.       |
| `ghost`       | Unframed content for assistant text or rich content.   |
| `destructive` | A destructive bubble for error or failed actions.      |

A bubble sizes to its content, up to 80% of the container width. The `ghost` variant removes the
max-width so assistant text and rich content can span the full row.

Upstream renders the ghost bubble's text with its site's Markdown component (Streamdown). Joinery
has no Markdown renderer, so the example writes out the HTML it renders.

## Alignment

Use `@align` on `Bubble` to align the bubble to the start or end of the conversation.

<Example @name="bubble-alignment" @title="Alignment" />

| `@align` | Description                                        |
| -------- | -------------------------------------------------- |
| `start`  | Align the bubble to the start of the conversation. |
| `end`    | Align the bubble to the end of the conversation.   |

**Note:** For chat interfaces, use alignment on the [`Message`](/components/message.md) component
itself, not the `Bubble` component. A message's `@align="end"` moves every bubble in it to the
end.

## Bubble Group

Use `BubbleGroup` to group consecutive bubbles from the same sender. Set the `@align` argument on
the `Bubble` component itself, not on the `BubbleGroup` component.

```text
BubbleGroup
├── Bubble
│   └── b.Content
└── Bubble
    └── b.Content
```

<Example @name="bubble-group-demo" @title="Bubble Group" />

## Links and Buttons

Upstream's `asChild` on `BubbleContent` turns a bubble into a link or button. In Joinery, give
the `Content` part `@as`. Or put its modifier on your own element or component, such as
`LinkTo`.

<Example @name="bubble-link-button" @title="Links and Buttons" />

```gts
import { on } from '@ember/modifier'
import { Bubble } from '@ember-joinery/ember'

<template>
  <Bubble @variant="muted" as |b|>
    <b.Content @as="button" {{on "click" this.reply}}>Click here</b.Content>
  </Bubble>
</template>
```

```gts
<Bubble @variant="muted" as |b|>
  <LinkTo @route="help" {{b.content}}>Open the help center</LinkTo>
</Bubble>
```

## Reactions

Use the `Reactions` part for bubble reactions. You can use it to show reactions or quick action
buttons. Use `@side` and `@align` to position the row. `@side="top"` anchors it to the upper
edge. Reactions overlap the bubble edge, so leave vertical space between rows. For this reason,
the examples below use a larger `gap`.

<Example @name="bubble-reactions" @title="Reactions" />

## Show More / Collapsible

Compose long bubble content with [`Collapsible`](/components/collapsible.md) to add a show more
or show less interaction. Use the collapsible's `trigger` modifier on a Button to
toggle the content.

<Example @name="bubble-collapsible" @title="Show More / Collapsible" />

Upstream puts `whitespace-pre-line` on the bubble's content. Joinery's example puts it on the
text alone. Glimmer keeps the whitespace between a template's elements. On the content, that
class shows this whitespace as blank lines. The example also makes the text the collapsible's
`Content`, with `@forceMount` so that the preview shows while closed. Thus the trigger's
`aria-controls` names an element, as an accessible disclosure needs.

## Tooltip

Wrap a bubble's control in a [`Tooltip`](/components/tooltip.md) to reveal metadata on hover,
such as when a message was read.

<Example @name="bubble-tooltip" @title="Tooltip" />

## Popover

Pair a bubble with a [`Popover`](/components/popover.md) to show more information on request. For
example, show the full error message of a failed action.

<Example @name="bubble-popover" @title="Popover" />

## API Reference

### Bubble

The root bubble wrapper.

| Argument   | Type                                                                                       | Default     | What it does                                        |
| ---------- | ------------------------------------------------------------------------------------------ | ----------- | --------------------------------------------------- |
| `@variant` | `"default" \| "secondary" \| "muted" \| "tinted" \| "outline" \| "ghost" \| "destructive"` | `"default"` | The bubble visual treatment                         |
| `@align`   | `"start" \| "end"`                                                                         | `"start"`   | The inline alignment of the bubble                  |
| `@as`      | tag name                                                                                   | `div`       | The tag to render                                   |
| `@name`    | `string`                                                                                   |             | Its name, for `BubbleHarness` (`data-test-jn-name`) |

It yields its parts: `Content` and `Reactions`. Each one is a component (`b.Content`) and also a
modifier for your own element (`<LinkTo {{b.content}}>`).

### Content

The bubble content wrapper: the framed surface.

| Argument | Type     | Default | What it does                                                        |
| -------- | -------- | ------- | ------------------------------------------------------------------- |
| `@as`    | tag name | `div`   | The tag to render: `button` or `a` (upstream's `asChild`, for tags) |

As a button or a link, it starts its text at the inline start. It shows a focus ring, and it
takes a hover colour from the variant.

### Reactions

Shows overlapped reactions for a bubble. The modifier takes `side=` and `align=`.

| Argument | Type                | Default    | What it does                                   |
| -------- | ------------------- | ---------- | ---------------------------------------------- |
| `@side`  | `"top" \| "bottom"` | `"bottom"` | The side of the bubble to anchor the reactions |
| `@align` | `"start" \| "end"`  | `"end"`    | The inline alignment of the reactions          |
| `@as`    | tag name            | `div`      | The tag to render                              |

### BubbleGroup

Groups consecutive bubbles from the same sender. It takes `@as` and `@name`, for
`BubbleGroupHarness`.

### Data attributes

| Part        | `class`                                                                                 | `data-slot`        | `data-test-jn-part`             |
| ----------- | --------------------------------------------------------------------------------------- | ------------------ | ------------------------------- |
| Bubble      | `jn-bubble jn-bubble-variant-<variant>`, `group/bubble`                                 | `bubble`           | (`data-test-jn="bubble"`)       |
| Content     | `jn-bubble-content`                                                                     | `bubble-content`   | `content`                       |
| Reactions   | `jn-bubble-reactions jn-bubble-reactions-side-<side> jn-bubble-reactions-align-<align>` | `bubble-reactions` | `reactions`                     |
| BubbleGroup | `jn-bubble-group`                                                                       | `bubble-group`     | (`data-test-jn="bubble-group"`) |

The bubble also has `data-variant` and `data-align`, and the reactions `data-side` and
`data-align`.

## Keyboard interactions

A bubble is not focusable. With `@as="button"`, `@as="a"` or the `content` modifier on a
`LinkTo`, its content is a button or a link. Then the content is in the tab order. `Enter`
follows a link, and `Enter` and `Space` press a button, as native elements do. The controls in
its reactions are also focusable.

## Accessibility

`Bubble` renders the presentational message surface. Keep conversation-level semantics on the
surrounding container. Follow the guidelines below.

### Labeling Reactions

Reactions render as a row of emoji. A screen reader reads each glyph with no context, and it
announces counters like `+8` as "plus eight". Group the row as a single image with a descriptive
`aria-label`, so that a screen reader announces it once. `role="img"` also hides the individual
emoji from assistive tech, so you do not need `aria-hidden`.

```gts
<b.Reactions role="img" aria-label="Reactions: thumbs up, fire, and 8 more">
  <span>👍</span>
  <span>🔥</span>
  <span>+8</span>
</b.Reactions>
```

When reactions are interactive, render buttons instead. Give icon-only buttons an
`aria-label`.

```gts
<b.Reactions>
  <Button aria-label="Thumbs up" @variant="secondary" @size="icon-xs">
    <Icon @icon={{ThumbsUp}} />
  </Button>
</b.Reactions>
```

### Interactive Bubbles

When a bubble is clickable, render its content as a real `<button>` or `<a>` (`@as`, or the
`content` modifier). Then it is focusable and exposes the correct role. The content has a
visible focus ring for interactive elements. The accessible name comes from the bubble text. You
do not need an extra label.

```gts
<Bubble @variant="muted" @align="end" as |b|>
  <b.Content @as="button" type="button" {{on "click" this.reply}}>
    I forgot my password
  </b.Content>
</Bubble>
```

### Meaning Beyond Color

Bubble variants signal role and tone with color. Pair them with text, alignment, or icons, so
that color is not the only signal of meaning. For a `destructive` bubble, keep the error context
in the message text. Do not depend on the color treatment.

### Upstream's colours and AA

The destructive bubble's text keeps upstream's colours: `--destructive` on its own 10% tint. In
the light themes, the contrast is about 4:1. WCAG AA asks 4.5:1 of its 14px text. The dark themes
pass. To meet AA, darken the text in your CSS, which wins over Joinery's:

```css
.jn-bubble-variant-destructive:not(.dark *) > .jn-bubble-content {
  color: color-mix(in oklab, var(--destructive), black 15%);
}
```

Upstream's collapsible example draws its Show more button `text-muted-foreground` on the muted
bubble's `--muted`. That also fails AA. For your own button, use `text-foreground` there.

## Testing

`BubbleHarness` from `@ember-joinery/test-support` drives a `<Bubble>`, and `BubbleGroupHarness`
a `<BubbleGroup>`:

```ts
import { BubbleHarness } from '@ember-joinery/test-support'

const reply = new BubbleHarness('reply') // <Bubble @name="reply">
await reply.read('text').should.equal('I forgot my password')
await reply.read('isInteractive').should.be.true()
await reply.click()
```

| `BubbleHarness`                   | What it is                                                  |
| --------------------------------- | ----------------------------------------------------------- |
| `text`                            | Its content's text, without the reactions                   |
| `variant`                         | Its `@variant`                                              |
| `align`                           | Its `@align`                                                |
| `content`, `reactions`            | Each part; throws without it                                |
| `hasReactions`                    | Whether it has reactions                                    |
| `reactionsLabel`                  | The reactions' `aria-label`, else their text; `''` without  |
| `reactionsSide`, `reactionsAlign` | The reactions' `@side` and `@align`, or `null` without them |
| `isInteractive`                   | Whether its content is a button or a link                   |
| `isFocused`                       | Whether its content has focus                               |
| `click()`                         | Clicks its content                                          |
| `focus()`                         | Focuses its content                                         |

| `BubbleGroupHarness` | What it is                                  |
| -------------------- | ------------------------------------------- |
| `bubbles`            | A `BubbleHarness` for each bubble, in order |

## Upstream

shadcn/ui's [Bubble](https://ui.shadcn.com/docs/components/radix/bubble), from
`apps/v4/registry/bases/radix/ui/bubble.tsx` at shadcn-ui/ui@8ab2771, shown in the Rhea style.
