# Dropdown Menu

A menu that a button opens, as Radix's `DropdownMenu`. Its content is a `role="menu"` in the
browser's top layer, against its trigger. The arrow keys, Home, End and typeahead move between
its items. Submenus open on hover, or on the arrow key that points into them. Escape or a press
outside closes it.

It covers ember-primitives' `Menu`, and the module also exports it with that name. It has no
styles. The styled [Dropdown Menu](/components/dropdown-menu.md) uses it, and [Context
Menu](/primitives/context-menu.md) shares its content and items.

<Example @name="dropdown-menu-headless" @title="ember-primitives' Menu" />

## Usage

```gts
import { DropdownMenu } from '@ember-joinery/primitives/dropdown-menu'

<template>
  <DropdownMenu as |m|>
    <m.Trigger class="my-button">Options</m.Trigger>
    <m.Content @align="start" @sideOffset={{4}} class="my-menu">
      <m.Label>My Account</m.Label>
      <m.Item @onSelect={{this.profile}}>Profile</m.Item>
      <m.CheckboxItem @checked={{this.compact}} @onCheckedChange={{this.setCompact}} as |item|>
        <item.Indicator>✓</item.Indicator>
        Compact
      </m.CheckboxItem>
      <m.RadioGroup @value={{this.theme}} @onValueChange={{this.setTheme}} as |g|>
        <g.Item @value="light" as |item|><item.Indicator>●</item.Indicator> Light</g.Item>
        <g.Item @value="dark" as |item|><item.Indicator>●</item.Indicator> Dark</g.Item>
      </m.RadioGroup>
      <m.Separator />
      <m.Sub as |s|>
        <s.Trigger>Invite users</s.Trigger>
        <s.Content class="my-menu"><m.Item>Email</m.Item></s.Content>
      </m.Sub>
    </m.Content>
  </DropdownMenu>
</template>
```

- **State.** Pass `@open` with `@onOpenChange` to control it, or start it with `@defaultOpen`.
  It yields `isOpen`, `open`, `close`, `toggle` and `setOpen`. A submenu's state works the same
  way. As in Radix, a submenu closes (`@onOpenChange(false)`) when its menu closes and when it
  goes away. Thus a submenu that your state holds open does not open again the next time its
  menu opens. As in Radix, you own the state of a checkbox item (`@checked`, `@onCheckedChange`)
  and a radio group (`@value`, `@onValueChange`).
- **Items.** To select an item, click it, press Enter or Space, or press the trigger and let go
  over the item. This calls `@onSelect` with a cancelable event. Then the menu closes, unless
  you prevented it. A disabled item cannot take focus, and the keys and typeahead skip it.
  `@textValue` is the text that typeahead matches. An item belongs to the menu content that it
  renders in, so `m.Item` works in a submenu too.
- **Your own elements.** Use `{{m.trigger}}`, `{{m.item}}`, `{{m.checkboxItem}}`, `{{m.group}}`,
  `{{m.label}}`, `{{m.separator}}` and `{{m.arrow}}`. A radio group yields `{{g.item value=…}}`,
  and a submenu yields `{{s.trigger}}`. Each part also takes `@as`.
- **Placement.** The content takes Radix's Popper arguments, with Radix's defaults: below the
  trigger, centred, touching it. A submenu goes beside its trigger, on the side that the text
  reads towards, aligned with its top. Where the browser has CSS anchor positioning, it places
  them. Elsewhere, Floating UI does (see [Anchor](/primitives/anchor.md)).
- **Focus.** When the keyboard opens the menu, focus goes to the first item. When the pointer
  opens it, focus goes to the content. Tab keeps focus in the menu. When the menu closes, focus
  goes back to the trigger.
- **The pointer.** An item takes focus when the pointer rests on it. A submenu opens 100ms after
  the pointer reaches its trigger. On its way to the submenu, the pointer can cross other items,
  and the submenu stays open. This is Radix's grace area: the triangle from where the pointer
  left the trigger to the submenu.
- **Modal.** By default, as in Radix, the menu is modal. The rest of the page ignores the
  pointer, is inert (see [`inertOthers`](/primitives/hide-others.md)) and does not scroll
  ([`scrollLock`](/primitives/scroll-lock.md)). `@modal={{false}}` leaves the page alone. Then,
  when focus goes outside, the menu closes.
- **Styles.** The contents are popovers in the top layer, so the browser's own popover styles
  apply. Style over them. They get Radix's custom properties:
  `--radix-dropdown-menu-content-transform-origin`, `-available-width`, `-available-height`, and
  `--radix-dropdown-menu-trigger-width` and `-height`. Items get `data-highlighted` while
  focused, and `data-disabled`. Checkbox and radio items also get `data-state`.

## From ember-primitives

ember-primitives' `Menu` is this component: `import { Menu } from
'@ember-joinery/primitives/dropdown-menu'`. Its `Trigger` and `trigger` modifier take
`@stopPropagation` and `@preventDefault` for the click. Its `Content` yields `Item` (with
`@onSelect`), `LinkItem` (with `@href`, `@includeActiveQueryParams` and `@activeOnSubPaths`) and
`Separator`. Its root takes `@placement`, `@offsetOptions`, `@flipOptions`, `@shiftOptions`,
`@middleware` and `@strategy`, and it yields `arrow` and `isOpen`.

As Radix's menu does, Joinery's menu opens on a press (when the pointer goes down), not on a
click. It moves between items with ArrowUp and ArrowDown only, as a vertical menu does.
ember-primitives' tabster mover takes all four arrows. Joinery's menu also adds what Radix's
has: checkbox and radio items, labels, groups, submenus and typeahead.

## API

| Argument                                                                                    | Type                      | Default | What it does                                              |
| ------------------------------------------------------------------------------------------- | ------------------------- | ------- | --------------------------------------------------------- |
| `@open`                                                                                     | `boolean`                 |         | Whether it is open, controlled                            |
| `@defaultOpen`                                                                              | `boolean`                 | `false` | Whether it starts open                                    |
| `@onOpenChange`                                                                             | `(open: boolean) => void` |         | Called with each state the user asks for                  |
| `@modal`                                                                                    | `boolean`                 | `true`  | Keep the pointer and focus in the menu, the page inert    |
| `@dir`                                                                                      | `"ltr" \| "rtl"`          |         | The direction, for the arrow keys and submenus' side      |
| `@placement`, `@offsetOptions`, `@flipOptions`, `@shiftOptions`, `@middleware`, `@strategy` |                           |         | ember-primitives' positioning, for its Content            |
| `@name`                                                                                     | `string`                  |         | Its name, for `DropdownMenuHarness` (`data-test-jn-name`) |

It yields `{ Trigger, Content, Portal, Group, Label, Item, LinkItem, CheckboxItem, RadioGroup,
Separator, Sub, Arrow, trigger, item, checkboxItem, group, label, separator, arrow, menu, isOpen,
open, close, toggle, setOpen }`. The Content also takes `@loop`, `@forceMount`, `@as`, and
Radix's `@onCloseAutoFocus`, `@onEscapeKeyDown`, `@onPointerDownOutside`, `@onFocusOutside` and
`@onInteractOutside`. A styled layer makes its own item modifiers with `menuItemPart(m.menu,
look)` and `menuCheckboxItemPart(m.menu, look)`, as the styled Dropdown Menu does.

## Testing

```ts
import { DropdownMenuHarness } from '@ember-joinery/test-support'

const menu = new DropdownMenuHarness()
await menu.openWithKeyboard()
await menu.read('highlighted').should.equal('Item 1')
```

The [Dropdown Menu](/components/dropdown-menu.md#testing) page lists its members.
