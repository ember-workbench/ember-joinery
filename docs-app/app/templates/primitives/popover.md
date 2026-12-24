# Popover

Rich content in a layer that a button opens, as Radix's `Popover`. While open, the content is in
the browser's top layer, against its trigger, and flips to stay in view. Escape or a press
outside closes it, and focus moves in and back. It also covers ember-primitives' `Popover`. It
has no styles. The styled [Popover](/components/popover.md) uses it.

<Example @name="popover-headless" @title="A popover of your own" />

## Usage

```gts
import { Popover } from '@ember-joinery/primitives/popover'

<template>
  <Popover as |p|>
    <p.Trigger class="my-button">Details</p.Trigger>
    <p.Content @side="bottom" @align="start" @sideOffset={{4}} class="my-popover">
      <p.Title>Dimensions</p.Title>
      <p.Description>Set the dimensions for the layer.</p.Description>
      <p.Close>Done</p.Close>
      <p.Arrow />
    </p.Content>
  </Popover>
</template>
```

- **State.** Pass `@open` with `@onOpenChange` to control it, or start it with `@defaultOpen`.
  It yields `isOpen`, `open`, `toggle` and `setOpen`.
- **Your own elements.** Each part has a modifier: `{{p.trigger}}`, `{{p.anchor}}`,
  `{{p.close}}`, `{{p.title}}`, `{{p.description}}` and `{{p.arrow}}`.
- **Placement.** The content takes Radix's Popper arguments (`@side`, `@align`, `@sideOffset`,
  `@alignOffset`, `@avoidCollisions`, `@collisionPadding`, `@sticky`, `@hideWhenDetached`,
  `@arrowPadding`). Their defaults are Radix's: below, centred, touching the trigger. An Anchor
  places it against something else. Where the browser has CSS anchor positioning, it places the
  content. Elsewhere, Floating UI does (see [Anchor](/primitives/anchor.md)).
- **Focus.** When it opens, focus moves to its first focusable element that is not a link, or to
  the content itself. Tab goes round inside it. When it closes, focus goes back to the trigger,
  unless the user pressed elsewhere. `@modal` keeps focus inside, and keeps the pointer off the
  rest of the page until it closes. As in Radix, the rest of the page is then also hidden from
  assistive technology ([`hideOthers`](/primitives/hide-others.md)). It also cannot scroll
  ([`scrollLock`](/primitives/scroll-lock.md)).
- **Its name.** The content has the `dialog` role. Its Title names it, or else its trigger does.
  Its Description describes it.
- **Styles.** The content is a popover in the top layer. Thus the browser's own popover styles
  apply (a border, padding, `Canvas` colours, `overflow: auto`). Style over them. It gets
  Radix's custom properties: `--radix-popover-content-transform-origin`,
  `--radix-popover-content-available-width` and `-height`, and `--radix-popover-trigger-width`
  and `-height`.
- **Animation.** It stays while a `data-state="closed"` animation runs (see
  [Presence](/primitives/presence.md)). `@forceMount` keeps it rendered while closed.

## From ember-primitives

ember-primitives' `Popover` positions content that you render yourself:
`<Popover @placement="top" @offsetOptions={{8}} as |p|>` with `{{p.reference}}` on the button
and `<p.Content>` inside an `{{#if}}`. Joinery's takes the same arguments (`@placement`,
`@offsetOptions`, `@flipOptions`, `@shiftOptions`, `@middleware` and `@strategy`, on the root or
the Content). It yields `reference` (the anchor), `setReference`, `arrow` and `data` (where the
content went) under the same names. It also keeps the state, so open it with its trigger (or
`@open`), not with an `{{#if}}`. Its Content takes `@as`.

One default is different. ember-primitives flips with `elementContext: 'both'`, so the content
also flips when a scroll container clips its trigger. Joinery's flips as Radix's does, which the
browser's own anchor positioning can do. For ember-primitives' behaviour, pass
`@flipOptions={{hash elementContext="both"}}`. Floating UI then positions it.

## API

| Argument                                                                                    | Type                      | Default | What it does                                         |
| ------------------------------------------------------------------------------------------- | ------------------------- | ------- | ---------------------------------------------------- |
| `@open`                                                                                     | `boolean`                 |         | Whether it is open, controlled                       |
| `@defaultOpen`                                                                              | `boolean`                 | `false` | Whether it starts open                               |
| `@onOpenChange`                                                                             | `(open: boolean) => void` |         | Called with each state the user asks for             |
| `@modal`                                                                                    | `boolean`                 | `false` | Keep focus inside; hide and lock the page behind     |
| `@placement`, `@offsetOptions`, `@flipOptions`, `@shiftOptions`, `@middleware`, `@strategy` |                           |         | ember-primitives' positioning, for its Content       |
| `@name`                                                                                     | `string`                  |         | Its name, for `PopoverHarness` (`data-test-jn-name`) |

It yields `{ Trigger, Anchor, Content, Close, Arrow, Title, Description, trigger, anchor,
close, title, description, arrow, reference, setReference, data, isOpen, isModal, open,
toggle, setOpen }`. The Content also takes `@forceMount`, `@as`, and Radix's
`@onOpenAutoFocus`, `@onCloseAutoFocus`, `@onEscapeKeyDown`, `@onPointerDownOutside`,
`@onFocusOutside` and `@onInteractOutside`. The Arrow takes `@width` and `@height` (10 and 5).

## Testing

```ts
import { PopoverHarness } from '@ember-joinery/test-support'

const popover = new PopoverHarness()
await popover.open()
await popover.read('isShown').should.be.true()
```

The [Popover](/components/popover.md#testing) page lists its members.
