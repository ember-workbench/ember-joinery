# Dismiss

Overlays close when you press Escape or press outside them. When several are open, the top one
closes first. The dismiss stack keeps that order for every open layer, as Radix's
`DismissableLayer` does:

- **Escape** goes to the top layer only. That layer closes, and the stack cancels the keydown.
  Thus nothing underneath (another layer, a `<dialog>`) closes with it.
- **A press outside** goes to every layer it lands outside of, top first.
- **Focus moving outside** goes to every layer it left.
- **A nested layer counts as inside** the one that it is in, wherever it renders. A layer whose
  element or trigger is inside another layer is nested in it. So a press in a submenu leaves its
  menu open. A press in the menu closes only the submenu.

<Example @name="dismiss-nested" @title="Nested panels" />

## Usage

```gts
import { array } from '@ember/helper'
import { dismissable } from '@ember-joinery/primitives/dismiss'
import { topLayer } from '@ember-joinery/primitives/layer'

<template>
  {{#if this.open}}
    <div {{topLayer}} {{dismissable onDismiss=this.close inside=(array this.trigger)}}>…</div>
  {{/if}}
</template>
```

`onDismiss` gets the reason (`escape-key`, `pointer-outside` or `focus-outside`). Close the
layer there. `inside` lists elements that count as part of the layer though they are outside it,
usually its trigger. Then a press on the trigger toggles the layer, and does not dismiss it and
open it again. The stack ignores events from before the layer opened, such as the press that
opened it. A touch waits for its click, so a finger that goes down to scroll closes nothing.

## Keeping a layer open

Each handler gets the event first. To keep the layer open, cancel the event
(`event.preventDefault()`):

| Argument               | Called when                           | With                                                      |
| ---------------------- | ------------------------------------- | --------------------------------------------------------- |
| `onEscapeKeyDown`      | Escape is pressed and this is the top | The `keydown`                                             |
| `onPointerDownOutside` | A pointer goes down outside it        | A `CustomEvent` whose `detail.originalEvent` is the press |
| `onFocusOutside`       | Focus moves outside it                | A `CustomEvent` whose `detail.originalEvent` is the focus |
| `onInteractOutside`    | Either of the last two, after its own | The same event                                            |

## Modal layers

`disableOutsidePointerEvents=true` makes everything outside the layer ignore the pointer, as a
modal menu does. It sets `pointer-events: none` on `<body>`, and `auto` on the layer and the
layers above it. Layers below it also stop getting presses outside them. When the layer closes,
everything goes back.

## Branches and the stack

`{{dismissableBranch}}` makes an element count as inside every layer, as Radix's
`DismissableLayer.Branch` does. Use it for something that sits beside the layers, such as a
toast region. `registerDismissable(element, options)` puts an element on the stack from
JavaScript. `dismissableLayers()` lists the stack, bottom first.

A [top layer](/primitives/top-layer.md) with `popover="auto"` is on the stack too, but the
browser closes it. While it is on top, the stack leaves Escape and presses to the browser.

## Testing

`@ember-joinery/test-support` presses the way a user does:

- `pressEscape(target?)` presses Escape where focus is (or on `target`);
- `press(element)` presses an element as a pointer does (`pointerdown`, then a click). The
  dismiss stack listens for `pointerdown`, which `click()` alone does not send;
- `pressOutside(target?)` presses outside every layer (on the test's root element by default).
