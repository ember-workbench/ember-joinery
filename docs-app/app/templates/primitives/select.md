# Select

A button that opens a list of options, as Radix's `Select`. The trigger is a `combobox`, and the
list is a `listbox` in the browser's top layer. With `item-aligned`, the list is over the
trigger, with the chosen option on its value. With `popper`, it is anchored below the trigger.
The select has no styles. The styled [Select](/components/select.md) uses it.

<Example @name="select-headless" @title="A select of your own" />

## Usage

```gts
import { Select } from '@ember-joinery/primitives/select'

<template>
  <Select @defaultValue="apple" as |s|>
    <s.Trigger aria-label="Fruit">
      <s.Value @placeholder="Pick a fruit" />
      <s.Icon />
    </s.Trigger>
    <s.Content>
      <s.ScrollUpButton>▲</s.ScrollUpButton>
      <s.Viewport>
        <s.Group>
          <s.Label>Fruits</s.Label>
          <s.Item @value="apple" as |item|>
            <item.ItemText>Apple</item.ItemText>
            <item.ItemIndicator>✓</item.ItemIndicator>
          </s.Item>
        </s.Group>
        <s.Separator />
      </s.Viewport>
      <s.ScrollDownButton>▼</s.ScrollDownButton>
    </s.Content>
  </Select>
</template>
```

- **State.** The value is `@value` with `@onValueChange`, or `@defaultValue`. The open state is
  `@open` with `@onOpenChange`, or `@defaultOpen`. It yields `value`, `isOpen`, `setOpen` and
  `setValue`.
- **The value.** `s.Value` shows the chosen option's `ItemText` (a copy of its nodes, kept up to
  date) or `@placeholder`. While the select is closed, its options still render off the page, as
  Radix renders them into a fragment. Thus the value and the trigger's typeahead know them.
- **Positions.** `@position="item-aligned"` (the default) places the list over its trigger, as a
  native select's menu opens. The chosen option's text is on the value. The list is as tall as
  fits 10px inside the viewport. `@position="popper"` anchors it with Radix's Popper arguments
  (`@side`, `@align` (`start`), `@sideOffset`, `@collisionPadding` (10)…). It also sets Radix's
  custom properties, `--radix-select-trigger-width` and the rest. `s.Arrow` points at the
  trigger, with `popper` only.
- **Scrolling.** `s.Viewport` scrolls the options, with no scrollbar. The scroll buttons render
  while it can scroll in their direction. A hover on one scrolls an option's height every 50ms.
- **Focus.** The trigger opens it on a mouse press, a touch's click, or Space, Enter and the
  arrows. After a mouse press, a release over an option chooses it, as in a native select. Focus
  goes to the chosen option and stays in the list. When the list closes, focus goes back to the
  trigger. A letter typed on the closed trigger chooses the next option that starts with it.
- **Modal.** While it is open, the rest of the page is inert and does not scroll. Escape closes
  it, and so do a press outside and a window that loses focus or changes size.
- **Forms.** Inside a `<form>` (or with `@form`), a hidden native `<select>` named `@formName`
  carries the value. It tells the form when the value changes, and takes the browser's autofill.

## From Radix

The select yields Radix's parts by name (`Trigger`, `Value`, `Icon`, `Content`, `Viewport`,
`Group`, `Label`, `Item`, `Separator`, `ScrollUpButton`, `ScrollDownButton`, `Arrow`). An Item
yields its `ItemText` and `ItemIndicator`. Radix's `name` is `@formName`, and `@name` names it
for `SelectHarness`. `Select.Portal` has no counterpart: the list is in the top layer, with no
portal.
