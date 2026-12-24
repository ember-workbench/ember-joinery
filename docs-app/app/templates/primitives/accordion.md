# Accordion

A stack of headings that each show and hide a section. It is Radix's `Accordion`, headless. It
also covers ember-primitives' accordion: its items yield `isExpanded`, and its header yields the
trigger. It has no styles. The styled [Accordion](/components/accordion.md) uses it.

<Example @name="accordion-headless" @title="Questions" @align="start" />

## Usage

```gts
import { Accordion } from '@ember-joinery/primitives/accordion'

<template>
  <Accordion @type="single" @collapsible={{true}} as |accordion|>
    <accordion.Item @value="accessible" as |item|>
      <item.Header as |header|>
        <header.Trigger>Is it accessible?</header.Trigger>
      </item.Header>
      <item.Content>Yes. It follows the WAI-ARIA accordion pattern.</item.Content>
    </accordion.Item>
  </Accordion>
</template>
```

- **`@type="single"`**: one item is open at a time. The value is a string, and `''` means none.
  Without `@collapsible`, the user cannot close the open item, and its trigger is
  `aria-disabled="true"`.
- **`@type="multiple"`**: any number of items can be open. The value is an array.
- **Each item** is a [Collapsible](/primitives/collapsible.md). `item.Header` is an `<h3>`, or
  the heading level that you set with `@as`. It holds `item.Trigger`, a button with
  `aria-expanded` and `aria-controls`. The header also yields the trigger, as `Trigger`.
  `item.Content` is a `region` that the trigger labels. The yielded `item.trigger` modifier
  makes your own element the trigger.
- **The keys**: the arrow keys along `@orientation` move between the triggers and wrap round. By
  default, they are up and down. When horizontal, they are left and right, swapped right to
  left. Home and End go to the first and the last trigger. The keys skip disabled triggers.
  Every trigger is in the tab order.
- **State**: use `@value` with `@onValueChange` to control it, or set `@defaultValue`.
  `@disabled` on the accordion or on an item disables it.
- **Animation**: as in Radix, the accordion measures the size of each content into
  `--radix-accordion-content-height` (and `--radix-collapsible-content-height`). Your keyframes
  can use it.

Each part has `data-state` (`open` or `closed`) and `data-orientation`. A disabled part also has
`data-disabled`. Items yield `isOpen`, `isDisabled` and `toggle`. They also yield `isExpanded`:
the same value, with its ember-primitives name. The accordion yields `value`.

### In a component

`AccordionState` is the accordion's behaviour: its value and its keys. `AccordionItemState` is
the behaviour of an item. It has a modifier for each part (`item`, `header`, `trigger`,
`content`) and their specs (`triggerSpec()`, `contentSpec()`). Use them in a component that
renders its own parts, as the styled accordion does.

## Testing

`AccordionHarness` drives the accordion. See [Accordion](/components/accordion.md#testing).
