# Context Menu

A menu that a right click opens, as Radix's `ContextMenu`. A right click on its trigger opens
the content at the pointer, in place of the browser's own menu. A long press by touch or pen
opens it too. Its content, items and submenus are a [Dropdown
Menu's](/primitives/dropdown-menu.md). It has no styles. The styled [Context
Menu](/components/context-menu.md) uses it.

<Example @name="context-menu-headless" @title="A context menu of your own" />

## Usage

```gts
import { ContextMenu } from '@ember-joinery/primitives/context-menu'

<template>
  <ContextMenu @onOpenChange={{this.opened}} as |c|>
    <c.Trigger class="my-area">Right click here</c.Trigger>
    <c.Content class="my-menu">
      <c.Item @onSelect={{this.back}}>Back</c.Item>
      <c.Item @disabled={{true}}>Forward</c.Item>
    </c.Content>
  </ContextMenu>
</template>
```

- **State.** As in Radix, the menu owns its state. `@onOpenChange` tells you when it opens and
  closes. It yields `isOpen` and `close`.
- **Opening.** A right click on the trigger opens it at the pointer. Another right click while
  it is open moves it there. A touch or a pen held still for 700ms opens it too. A move before
  that is a scroll, and cancels it. `@disabled` on the trigger leaves the browser's own menu
  alone.
- **Placement.** The content goes to the right of the pointer, level with it, 2px off. It flips
  to stay in view. This is Radix's placement, and the content of a context menu cannot change
  it.
- **Focus.** When the menu opens, focus moves to the menu. When it closes, focus goes back where
  it was, unless the user went elsewhere.
- **Styles.** Its custom properties are `--radix-context-menu-content-transform-origin` and the
  rest. They are a dropdown menu's, with `context-menu` in their names.

## API

| Argument        | Type                      | Default | What it does                                             |
| --------------- | ------------------------- | ------- | -------------------------------------------------------- |
| `@onOpenChange` | `(open: boolean) => void` |         | Called with each state the user asks for                 |
| `@modal`        | `boolean`                 | `true`  | Keep the pointer and focus in the menu, the page inert   |
| `@dir`          | `"ltr" \| "rtl"`          |         | The direction, for the arrow keys and submenus' side     |
| `@name`         | `string`                  |         | Its name, for `ContextMenuHarness` (`data-test-jn-name`) |

It yields `{ Trigger, Content, Portal, Group, Label, Item, LinkItem, CheckboxItem, RadioGroup,
Separator, Sub, Arrow, trigger, item, checkboxItem, group, label, separator, menu, isOpen,
close }`. The trigger is a `<span>` (`@as` for another tag). Its modifier, `{{c.trigger}}`,
makes your own element the area.

## Testing

```ts
import { ContextMenuHarness } from '@ember-joinery/test-support'

const menu = new ContextMenuHarness()
await menu.open({ x: 120, y: 80 })
await menu.longPress()
```

The [Context Menu](/components/context-menu.md#testing) page lists its members.
