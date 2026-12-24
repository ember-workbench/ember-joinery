# Portal

Renders content somewhere else in the document, as ember-primitives' and Radix's `Portal` do.
The place is a named target, an element, an element's id, or the end of `<body>`. The content
stays its component's own: its state, its actions, its destruction. Only its DOM moves. Use it
for components that change the layout of the page, or to get around z-index issues.

Joinery's overlays do not need one: the [top layer](/primitives/top-layer.md) puts them above
everything without a move. Use a portal where the DOM position itself matters, for example to
render into another region of the page.

<Example @name="portal-tray" @title="A card's note, in the tray" />

## Usage

```gts
import { Portal, PortalTargets } from '@ember-joinery/primitives/portal'

<template>
  {{! once, in the application template }}
  <PortalTargets />

  <Portal @to="popover">…</Portal>
</template>
```

**`@to` accepts any valid CSS selector** (like `[data-portal-target]`, `.my-class`, `#my-id`).
It also accepts a target's name (like `popover`, `tooltip` or `modal`), or an element. A
`<Portal>` renders into the nearest target that it can find above it. This permits layers: a
modal can have its own targets, so its tooltips and popovers render inside it.

This example shows nested portals:

<Example @name="portal-nesting" @title="Three layers, each in the one before" />

### Component-controlled layout

With portals, sub-components (or even sub-routes) can render into elements outside of their
hierarchy. With `@append`, each portal adds to what the target holds:

<Example @name="portal-layout" @title="Two components fill one layout" />

### Why not `in-element`?

Ember's built-in
[`in-element`](https://api.emberjs.com/ember/release/classes/Ember.Templates.helpers/methods/in-element?anchor=in-element)
renders into an element, but you must find the element yourself:

```hbs
{{#in-element (getElementSomehow)}}
  content portaled to the element
{{/in-element}}
```

`Portal` finds it by a target's name or a selector, nearest first. This includes a target that
renders after the portal. [ember-wormhole](https://github.com/yapplabs/ember-wormhole) and
[ember-stargate](https://github.com/simonihmig/ember-stargate) solve the same problem. The two
sections below show `Portal` used in each of their ways.

### `@to` can be an element

You can create the element at runtime (to render off screen), or use any other element that you
have.

<Example @name="portal-element" @title="An element made in JavaScript" />

### ember-wormhole

To migrate from ember-wormhole, use `@wormhole`. It takes an element's id (with or without the
`#`), any other selector, or an element:

<Example @name="portal-wormhole" @title="By id, as ember-wormhole" />

The wormhole way expects the element in the document by the end of the render. It is not
reactive, and it does not nest. Thus it is an argument of its own, not `@to`. Where the element
is in the document already, the content renders at once. Unlike the other ways, it always
appends to the target.

### ember-stargate

ember-stargate registers its targets by name. `<PortalTarget @name>` does the same. The portals
find it whatever the order of the two, also when nested:

<Example @name="portal-stargate" @title="A target registered by name" />

## Portal targets

`<PortalTargets />` renders ember-primitives' three targets, for popovers, tooltips and modals,
as `<div>`s with a `data-portal-name`:

```html
<div data-portal-name="joinery__portal-targets__popover"></div>
<div data-portal-name="joinery__portal-targets__tooltip"></div>
<div data-portal-name="joinery__portal-targets__modal"></div>
```

`@to` finds the nearest one above the portal, by short name (`popover`, `tooltip`, `modal`) or
full name (`PORTALS.popover`). Render `<PortalTargets />` again inside a modal, and the content
of the modal gets its own targets. Then a tooltip there renders above the modal, not behind it.
`<PortalTarget @name="tray" />` adds a target of your own, which can render before or after its
portals.

## API

| Argument    | Type                  | What it does                                                                                        |
| ----------- | --------------------- | --------------------------------------------------------------------------------------------------- |
| `@to`       | `string` \| `Element` | A target's name, a selector, or an element. Without it (or `@wormhole`), the end of `<body>`        |
| `@append`   | `boolean`             | Add to what the target holds, instead of replacing it. Default `false`; `<body>` is always appended |
| `@wormhole` | `string` \| `Element` | ember-wormhole's way: an element's id, a selector, or an element. Always appends                    |

`wormhole(query)` finds the element for an id or a selector. `findNearestTarget(origin,
name)` finds the target that a portal at `origin` would use.

## Accessibility

A portal breaks how the browser handles focus, and how it returns focus to elements. Content
that renders elsewhere is also elsewhere in the tab order. Where it takes focus, as a modal or a
popover does, keep the element that had focus. Give focus back when the content goes. Joinery's
overlays do this for you ([`focusScope`](/primitives/focus-scope.md)), on the top layer.

## Testing

A part that renders somewhere else names its component in `data-test-jn-owner` (the root's
`id`). The harnesses follow it, so `card.part('note')` finds the note in the tray, as the
example's test does.
