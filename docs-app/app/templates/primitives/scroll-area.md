# Scroll Area

A scrollable area with scrollbars of its own drawing, as Radix's `ScrollArea` (which shadcn's
[Scroll Area](/components/scroll-area.md) wraps). The content scrolls natively, with the wheel,
touch and the keyboard. The area hides the browser's scrollbars, and shows its own when they are
needed.

<Example @name="scroll-area-headless" @title="A list with a scrollbar of its own" />

## Usage

```gts
import { ScrollArea } from '@ember-joinery/primitives/scroll-area'

<template>
  <ScrollArea @type="auto" class="h-48 w-56 overflow-hidden" as |s|>
    <s.Viewport class="size-full">…</s.Viewport>
    <s.Scrollbar class="flex w-2 p-px" as |bar|>
      <bar.Thumb class="flex-1 rounded-full bg-border" />
    </s.Scrollbar>
    <s.Scrollbar @orientation="horizontal" class="flex h-2 flex-col p-px" as |bar|>
      <bar.Thumb class="flex-1 rounded-full bg-border" />
    </s.Scrollbar>
    <s.Corner />
  </ScrollArea>
</template>
```

The parts are also components of their own (`ScrollAreaViewport`, `ScrollAreaScrollbar`,
`ScrollAreaThumb`, `ScrollAreaCorner`). They find their area through the DOM. Thus a scrollbar
can go anywhere inside it, even inside the viewport, and still sits against the area.

The primitive has no styles but the ones that Radix sets. The area is `position: relative`. The
viewport scrolls in the directions that it has a scrollbar for, and hides the browser's
scrollbars. Each scrollbar goes along its edge, past the corner, on the side where the text
ends. Size the scrollbars and their thumbs yourself. The thumb's length is
`--radix-scroll-area-thumb-height` (or `-width`), set on its scrollbar.

### When the scrollbars show

`@type` is Radix's: with `hover` (the default), a scrollbar shows while the pointer is over the
area. With `scroll`, it shows while the area scrolls. With `auto`, it shows whenever the content
overflows, and with `always`, at all times. Except with `always`, a scrollbar shows only when
the content overflows in its direction. It goes `@scrollHideDelay` ms (600) after the pointer
leaves or the scrolling stops. A scrollbar with `@forceMount` stays rendered, with
`data-state="hidden"`, for CSS of your own.

### Scrolling

The thumb follows the scroll position, and you can drag it. A press on the track scrolls there.
The wheel over a scrollbar scrolls the viewport. The page does not scroll while the viewport
still can. Right to left, the horizontal thumb starts on the right, as the scroll position does.

The viewport takes focus (`tabindex="0"`), so a keyboard can scroll it when nothing inside can
take focus. Chrome makes scrollers focusable in the same way. Radix's viewport does not.

## API

| Part            | Arguments                                           |
| --------------- | --------------------------------------------------- |
| `<ScrollArea>`  | `@type`, `@scrollHideDelay`, `@dir`, `@as`, `@name` |
| `<s.Viewport>`  | `@as`                                               |
| `<s.Scrollbar>` | `@orientation` (`vertical`), `@forceMount`, `@as`   |
| `<bar.Thumb>`   | `@forceMount`, `@as`                                |
| `<s.Corner>`    | `@as`                                               |

`ScrollAreaState` is the engine that the component uses. `thumbSize`, `thumbOffset` and
`scrollFromPointer` are its math, as Radix does it.

## Testing

`ScrollAreaHarness` drives the area. See [Scroll Area's
page](/components/scroll-area.md#testing).

## Upstream

Radix's [Scroll Area](https://www.radix-ui.com/primitives/docs/components/scroll-area)
(`@radix-ui/react-scroll-area` 1.2.10, which radix-ui 1.4.3 uses).
