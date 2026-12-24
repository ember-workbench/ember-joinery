# Top Layer

Popovers, menus and tooltips must show above everything, whatever their containers' `overflow`,
`z-index` or `transform`. Radix moves them to the end of `<body>` with a portal. Joinery puts
them in the browser's **top layer** instead, with the Popover API. It leaves them where they are
in the DOM. Their events, focus order and CSS inheritance stay those of the component that
renders them.

<Example @name="layer-escape-overflow" @title="A popover the card can't clip" />

## Usage

```gts
import { topLayer } from '@ember-joinery/primitives/layer'

<template>
  {{#if this.open}}
    <div {{topLayer}}>Above everything</div>
  {{/if}}
</template>
```

`{{topLayer}}` sets `popover` on the element and calls `showPopover()` after the render. When
the element goes, it leaves the top layer. Layers stack in the order that they open. A layer
inside another always goes above it, even when both open in the same render.

## Manual or auto

| `popover=`           | Who closes it                                                                                                                                                                                           |
| -------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `"manual"` (default) | You do, when you remove the element. Pair it with [`{{dismissable}}`](/primitives/dismiss.md) for Escape and presses outside, as Joinery's components do                                                |
| `"auto"`             | The browser: Escape and a press outside close it (light dismiss). Another popover that opens also closes it, unless this one is inside it. `@onHide` tells you, so your component's state can follow it |

```gts
<div {{topLayer popover="auto" source=this.trigger onHide=this.close}}>…</div>
```

`source` is the element that opened it. If the trigger of an auto popover is in another popover,
the auto popover stays open with that one. This is true wherever the popover is in the DOM.

## Styles

The browser's popover styles apply to the element: a border, padding, `Canvas` colours and
`overflow: auto`. They also centre it in the viewport (`inset: 0`, `margin: auto`). Style the
element over them. Position it against its trigger with [`anchorTo`](/primitives/anchor.md),
which replaces the positioning styles. An arrow outside the element's box needs
`overflow: visible`.

## API

| Argument  | Type                   | What it does                                       |
| --------- | ---------------------- | -------------------------------------------------- |
| `popover` | `'manual'` \| `'auto'` | Who closes it. Default `manual`                    |
| `source`  | `Element`              | The element that opened it, for nesting            |
| `onHide`  | `() => void`           | Called when the browser hides it (an auto popover) |

`isInTopLayer(element)` says whether an element is in the top layer now (an open popover or a
modal `<dialog>`). `supportsPopover()` says whether the browser has the Popover API (every
supported browser does).

## Testing

`isInTopLayer(element)` from `@ember-joinery/test-support` reads the same thing in a test.
Layers show after the render, and `settled()` waits for that. Thus after `await click(trigger)`,
the content is already in the top layer.
