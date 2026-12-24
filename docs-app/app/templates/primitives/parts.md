# Parts

Joinery's components yield their parts (`<d.Trigger>`, `<d.Content>`). In Radix, a part can
render as your own element with `asChild`. Joinery has two ways to do that:

- **`@as`** renders the part as another tag: `<d.Trigger @as="span">`.
- **A part modifier** makes any element or component the part: `<LinkTo {{d.trigger}}>`. Each
  component yields one for each part that you can render yourself.

<Example @name="as-part" @title="One part, two elements" />

## `@as`

Every part takes `@as`, a tag name. Inside a component, `As` does the swap:

```gts
import { As } from '@ember-joinery/primitives/as'

<template>
  <As @as={{@as}} @tag="button" ...attributes {{@part}}>{{yield}}</As>
</template>
```

It renders `@as`, or else `@tag`, with the attributes, modifiers and block that you give it. It
uses Ember's built-in `element` helper on Ember 7.1 and later.

Ember 6.12 has no such helper, so there it renders a classic component. Its element also gets
the `id="ember…"` and `ember-view` class that Ember gives every classic component. A part's own
`id` replaces that id. Do not depend on either. Only a 6.12 build includes that fallback.

## Part modifiers

`part()` makes a modifier that turns an element into one of a component's parts. It sets the
part's attributes (its ARIA, `data-state`, `data-slot`, `data-test-jn-part`) and adds its
classes. It listens for its events. It keeps them current as the component's state changes.

```gts
import { part } from '@ember-joinery/primitives/part'

class Collapsible extends Component {
  open = controllable(this, 'open', false)

  trigger = part(() => ({
    attributes: {
      'aria-expanded': String(this.open.value),
      'data-state': this.open.value ? 'open' : 'closed',
      'data-test-jn-part': 'trigger',
    },
    on: { click: () => this.open.set(open => !open) },
  }))

  <template>
    {{yield (hash Trigger=(component Trigger part=this.trigger) trigger=this.trigger)}}
  </template>
}
```

Then the caller picks the element:

```gts
<Collapsible as |c|>
  <c.Trigger>Details</c.Trigger>                 {{! the part's own button }}
  <LinkTo @route="details" {{c.trigger}}>Details</LinkTo>  {{! or any element }}
</Collapsible>
```

How a part meets the element's own attributes:

- The part's attributes win, except `class`, which adds to the element's classes. An attribute
  the part stops setting goes back to the element's own value.
- An attribute that you give as a function merges with the element's own attribute instead.
  `'aria-describedby': own => joinTokens(this.descriptionId, own)` keeps the caller's ids after
  the part's. The part calls it again whenever either changes. `joinTokens()`, from the same
  module, joins space-separated lists with no repeats (`undefined` when nothing is left).
- Both rules hold when the element's own attributes re-render. LinkTo re-renders its `class`
  (for `active`) on every route change, and `title={{this.title}}` changes with its value. The
  part puts its own classes and attributes back. It keeps the element's new value for when it
  stops setting that attribute.
- Two parts on one element (a tooltip's trigger and a dialog's): their classes add up. For an
  attribute that both set, the last to set it wins.
- On events, listeners that come before the part modifier run first (put `...attributes` before
  it). As in Radix, they can stop the part's listener with `event.preventDefault()`.
- A part can take arguments, such as an item's value: `part((named) => …)` for
  `<a {{m.item value="profile"}}>`.
- The function's `this` is the modifier, which has the app's owner. A `function` (not an arrow)
  can pass it to `translate(this, message)` for a built-in string in the app's language.
- The part calls `element: (element) => cleanup` in the spec once with the element. Use it to
  keep the element for focus or positioning.

## Testing

A part has the same `data-test-jn-part` either way, so the component's harness finds it.
