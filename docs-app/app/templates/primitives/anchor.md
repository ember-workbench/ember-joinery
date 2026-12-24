# Anchor

Places one element against another, as Radix's Popper and ember-primitives' floating-ui
utilities do. It puts the element on a side of the other, at an alignment. It flips to the other
side when there is no room, and shifts to stay in view. Where the browser has [CSS anchor
positioning](https://developer.mozilla.org/en-US/docs/Web/CSS/CSS_anchor_positioning), the
browser does the positioning. The position then follows scrolling with no JavaScript. Elsewhere,
[Floating UI](https://floating-ui.com/) does it.

<Example @name="anchor-placement" @title="Side and alignment" />

## Usage

Put the `anchorTo` modifier on the floating element, with the anchor. The anchor is an element,
a selector, or a Floating UI virtual element: a point, for a context menu.

```gts
import { anchorTo } from '@ember-joinery/primitives/anchor'
import { topLayer } from '@ember-joinery/primitives/layer'

<template>
  <button id="more" type="button">More</button>
  <div {{topLayer}} {{anchorTo "#more" side="bottom" align="start" sideOffset=4}}>…</div>
</template>
```

`FloatingUI` is ember-primitives' component. It has no element of its own. It yields a modifier
for the reference and one for the floating element (`undefined` until the reference has
rendered). It also yields the data of where the floating element went.

```gts
import { FloatingUI } from '@ember-joinery/primitives/anchor'

<template>
  <FloatingUI @placement="bottom-start" @offsetOptions={{8}} as |reference floating util|>
    <button type="button" {{reference}}>More</button>
    {{#if floating}}
      <div {{floating}}>Placed {{util.data.placement}}</div>
    {{/if}}
  </FloatingUI>
</template>
```

In JavaScript, `anchor(floating, reference, options)` does the same and returns a function
that stops it.

## What the floating element gets

| On the element                                     | What it is                                                           |
| -------------------------------------------------- | -------------------------------------------------------------------- |
| `data-side`                                        | The side it ended up on, after any flip: `top`, `right`, `bottom`…   |
| `data-align`                                       | Where along that side: `start`, `center` or `end`                    |
| `--jn-anchor-width`, `--jn-anchor-height`          | The anchor's size, to make a menu as wide as its trigger             |
| `--jn-anchor-available-width`, `-available-height` | The room between the anchor and the viewport's edge                  |
| `--jn-anchor-transform-origin`                     | Where it grows from (the arrow's tip, or the edge facing the anchor) |

shadcn's styles animate on `data-side` (`data-[side=bottom]:slide-in-from-top-2`). Joinery's
components map the custom properties to the names that shadcn's styles read
(`--radix-popover-content-transform-origin`). Joinery sets the anchor's size on the element
before it measures the element. Floating UI places the element again when those properties
change its size. Thus an element as wide as its anchor gets that width the first time.

The element goes straight to its place. A transition of its own on the properties that place it
stops short (`duration-100` leaves `transition-property` at `all`). An element that gets its
size from its anchor can cause the browser's "ResizeObserver loop" message. Joinery does not
report this message as an error (`ignoreROError()`). When the anchoring stops, Joinery puts back
everything that it set.

## Options

`anchorTo`, `FloatingUI` and `anchor()` take Radix's Popper arguments and ember-primitives'
floating-ui ones. Where both name the same thing, Radix's win.

| Option                                       | Default  | What it does                                                                                                |
| -------------------------------------------- | -------- | ----------------------------------------------------------------------------------------------------------- |
| `side`                                       | `bottom` | The side of the anchor: `top`, `right`, `bottom` or `left`                                                  |
| `align`                                      | `center` | Where along it: `start`, `center` or `end`. `start` is the inline start, so the right edge in RTL           |
| `sideOffset`                                 | `0`      | The distance from the anchor, in pixels                                                                     |
| `alignOffset`                                | `0`      | A shift from the `start` or `end` edge, in pixels                                                           |
| `avoidCollisions`                            | `true`   | Flip and shift to stay in view                                                                              |
| `collisionPadding`                           | `0`      | How far from the viewport's edges to stay                                                                   |
| `sticky`                                     | `always` | `partial` stops it shifting past its anchor (Radix's default)                                               |
| `hideWhenDetached`                           | `true`   | Hide it while the anchor is scrolled out of view                                                            |
| `arrow`, `arrowPadding`                      |          | An arrow element inside it, placed and turned to point at the anchor as Radix's `PopperArrow` is            |
| `strategy`                                   | `fixed`  | The CSS `position`: `fixed` or `absolute`                                                                   |
| `placement`                                  | `bottom` | Floating UI's placement, such as `top-start`                                                                |
| `offsetOptions`                              | `0`      | Floating UI's offset: a distance, `{ mainAxis, crossAxis, alignmentAxis }`, or a function                   |
| `flipOptions`, `shiftOptions`, `hideOptions` |          | Floating UI's options for those. `flipOptions.elementContext: 'both'` also flips when the anchor is clipped |
| `middleware`                                 |          | More Floating UI middleware                                                                                 |
| `setData`                                    |          | Called with where it went, every time it moves (`anchorTo` only; `FloatingUI` yields it)                    |

## CSS anchor positioning, or Floating UI

`anchorMode(reference, options)` tells which one positions an element. It gives `css` where the
browser has anchor positioning and CSS can express every option. Otherwise, it gives
`floating-ui`. These cases need Floating UI: custom `middleware`, an `offsetOptions` function, a
virtual reference and collision padding. A cross-axis offset on a centred element needs it too.
So do Floating UI-only settings in `flipOptions`, `shiftOptions` or `hideOptions`. The same
module exports Floating UI's `exposeMetadata` and ember-primitives' `flipTo` middleware, and
`transformOrigin`.

Each time Joinery anchors an element, it picks the mode from `supportsAnchorPositioning()` and
`globalThis.JOINERY_ANCHOR_FALLBACK`. When that flag is `true`, Floating UI does the positioning
everywhere. CI runs the whole test suite a second time that way.

## Testing

`placementOf(element)` from `@ember-joinery/test-support` reads `data-side` and `data-align`.
`settled()` waits until the element is in place. `setupAnchorFallback(hooks)` forces Floating UI
for the tests of a module. Thus a test can cover both modes, as the example on this page does.
