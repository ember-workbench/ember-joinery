# Collapsible

A trigger that shows and hides a panel: Radix's `Collapsible`, headless. It has no styles. The
styled [Collapsible](/components/collapsible.md) is the same, with shadcn's `data-slot`s. Each
item of an [Accordion](/primitives/accordion.md) is a collapsible.

<Example @name="collapsible-headless" @title="A disclosure" @align="start" />

## Usage

```gts
import { Collapsible } from '@ember-joinery/primitives/collapsible'

<template>
  <Collapsible @defaultOpen={{true}} as |c|>
    <c.Trigger>Can I use this in my project?</c.Trigger>
    <c.Content>Yes. Free to use for personal and commercial projects.</c.Content>
  </Collapsible>
</template>
```

- **The trigger** is a `<button type="button">` with `aria-expanded` and `aria-controls`. Or put
  the yielded `c.trigger` modifier on an element of your own. A `<button>` without a `type`
  becomes `type="button"`.
- **The content** is always in the document, so `aria-controls` always names it. While closed,
  it is `hidden` and empty. When it closes, it stays shown until its exit animation on
  `data-state="closed"` ends. [Presence](/primitives/presence.md) does this.
- **Its size** goes into `--radix-collapsible-content-height` and `-width` each time it opens or
  closes. The collapsible pauses its animation while it measures. Thus a keyframe can animate
  the height to or from that size, as the example does. Content that is open from the start does
  not animate in. As in Radix, the collapsible does not measure it until it first changes.
- **State**: `@open` with `@onOpenChange` to control it, or `@defaultOpen` to start it open.
  `@disabled` disables the trigger.

`@forceMount={{true}}` on `c.Content` keeps it rendered and shown while closed, so you can
animate it yourself. Every part takes `@as` for another tag, and attributes.

### In a component

`CollapsibleState` is the behaviour, for a component that renders its own parts, as the styled
one does. Its `triggerSpec()` and `contentSpec({ shown })` are what the parts put on their
elements. Thus a component can add its own attributes in a `part()` of its own. Given the state
and that part, `CollapsibleContent` renders the content with its presence:

```ts
import { CollapsibleState } from '@ember-joinery/primitives/collapsible'
import { part } from '@ember-joinery/primitives/part'

class Disclosure extends Component {
  collapsible = new CollapsibleState({ open: () => this.args.open })
  trigger = part(() => {
    const spec = this.collapsible.triggerSpec()
    return { ...spec, attributes: { ...spec.attributes, 'data-slot': 'disclosure-trigger' } }
  })
}
```

## API

| Argument        | Type                      | Default | What it does                                |
| --------------- | ------------------------- | ------- | ------------------------------------------- |
| `@open`         | `boolean`                 |         | The controlled open state                   |
| `@defaultOpen`  | `boolean`                 | `false` | Whether it starts open, when uncontrolled   |
| `@onOpenChange` | `(open: boolean) => void` |         | Called with each new open state             |
| `@disabled`     | `boolean`                 | `false` | Whether the trigger cannot open or close it |
| `@as`           | tag name                  | `div`   | The tag to render                           |
| `@name`         | `string`                  |         | Its name, for `CollapsibleHarness`          |

It yields `Trigger`, `Content`, `trigger` (the modifier), `isOpen` and `toggle`. Every part has
`data-state` (`open` or `closed`). A disabled part also has `data-disabled`.

## Testing

`CollapsibleHarness` drives the collapsible. See
[Collapsible](/components/collapsible.md#testing).
