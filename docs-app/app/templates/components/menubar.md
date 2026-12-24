# Menubar

A menu that is always visible, common in desktop applications. It gives quick access to a consistent
set of commands.

<Example @name="menubar-demo" @title="Menubar" />

## Installation

```bash
pnpm add @ember-joinery/ember lucide
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add menubar
```

It also copies the components that it uses: Icon.

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { Menubar } from '@ember-joinery/ember'
```

## Usage

`<Menubar>` yields its menus, and each menu yields its parts:

```gts
import { Menubar } from '@ember-joinery/ember'

<template>
  <Menubar as |bar|>
    <bar.Menu as |m|>
      <m.Trigger>File</m.Trigger>
      <m.Content>
        <m.Group>
          <m.Item>
            New Tab
            <m.Shortcut>⌘T</m.Shortcut>
          </m.Item>
          <m.Item>New Window</m.Item>
        </m.Group>
        <m.Separator />
        <m.Group>
          <m.Item>Share</m.Item>
          <m.Item>Print</m.Item>
        </m.Group>
      </m.Content>
    </bar.Menu>
  </Menubar>
</template>
```

The content, items, checkbox and radio items, labels, separators, shortcuts and submenus of each
menu are a [Dropdown Menu's](/components/dropdown-menu.md). They have `menubar` in their classes and
`data-slot`s. The menubar's `@value` tells which menu is open (a menu's own `@value`, or `''` for
none). The menubar keeps this value itself, or you keep it with `@onValueChange`.

## Composition

Use the following composition to build a `Menubar`:

```text
Menubar (as |bar|)
├── bar.Menu (as |m|)
│   ├── m.Trigger
│   └── m.Content
│       ├── m.Group
│       │   ├── m.Label
│       │   ├── m.Item
│       │   └── m.Item
│       ├── m.Separator
│       ├── m.Group
│       │   ├── m.Label
│       │   ├── m.CheckboxItem
│       │   └── m.CheckboxItem
│       ├── m.Separator
│       ├── m.Group
│       │   ├── m.Label
│       │   └── m.RadioGroup (as |g|)
│       │       ├── g.Item
│       │       └── g.Item
│       └── m.Sub (as |s|)
│           ├── s.Trigger
│           └── s.Content
│               └── m.Group
│                   ├── m.Label
│                   ├── m.Item
│                   └── m.Item
└── bar.Menu (as |m|)
    ├── m.Trigger
    └── m.Content
        └── m.Group
            ├── m.Label
            ├── m.Item
            └── m.Item
```

## Checkbox

Use `m.CheckboxItem` for toggleable options.

<Example @name="menubar-checkbox" @title="Checkbox" />

As on ui.shadcn.com, the items keep the state that they start with. A checkbox item's state is
always `@checked`, which `@onCheckedChange` asks you to change. To make an item toggle, keep its
state in a `@tracked` field of your own. The
[Dropdown Menu's checkboxes](/components/dropdown-menu.md#checkboxes) do the same.

## Radio

Use `m.RadioGroup` and its items for single-select options.

<Example @name="menubar-radio" @title="Radio" />

## Submenu

Use `m.Sub`, its `s.Trigger` and `s.Content` for nested menus.

<Example @name="menubar-submenu" @title="Submenu" />

## With Icons

<Example @name="menubar-icons" @title="With Icons" />

## RTL

Joinery's components get their direction from the nearest `dir` (see
[Direction](/primitives/direction.md)). Right to left, ArrowLeft moves to the next menu. ArrowRight
moves to the previous one. Submenus open to the left. Their chevrons point left. Each menu lines up
with the right edge of its trigger.

<Example @name="menubar-rtl" @title="RTL" @dir="rtl" />

## API Reference

### Menubar

| Argument         | Type                      | Default | What it does                                                  |
| ---------------- | ------------------------- | ------- | ------------------------------------------------------------- |
| `@value`         | `string`                  |         | The open menu's `@value`, or `''`: controlled                 |
| `@defaultValue`  | `string`                  | `''`    | The menu open at first, uncontrolled                          |
| `@onValueChange` | `(value: string) => void` |         | Called with each menu the user opens, and `''` when it closes |
| `@loop`          | `boolean`                 | `true`  | The arrow keys go round from the last menu to the first       |
| `@dir`           | `"ltr" \| "rtl"`          |         | The direction, when the document's should not decide          |
| `@name`          | `string`                  |         | Its name, for `MenubarHarness` (`data-test-jn-name`)          |
| `@as`            | `string`                  | `div`   | The tag to render                                             |

It renders a `role="menubar"` and yields `{ Menu, value, close }`.

### bar.Menu

`@value` names it for the menubar's `@value` (an id of its own without it). It renders nothing
of its own and yields `{ Trigger, Content, Portal, Group, Label, Item, LinkItem, CheckboxItem,
RadioGroup, Separator, Shortcut, Sub, Arrow, trigger, item, checkboxItem, value, isOpen, open,
close }`.

### m.Trigger

A `<button>` in the bar (`@as` for another tag), a `role="menuitem"` that opens its menu.
`@disabled` keeps it shut, and the arrow keys pass over it. `{{m.trigger}}` makes your own element
the trigger, with the Trigger's classes and attributes: `<button {{m.trigger}}>`.

### m.Content

It goes below its trigger, as upstream's does. It lines up with the start of the trigger, 4px before
it (`@alignOffset={{-4}}`), and 8px off (`@sideOffset={{8}}`). It flips to stay in view. It takes
Radix's Popper arguments and handlers, as a
[Dropdown Menu's content](/components/dropdown-menu.md#mcontent) does. But it is not modal: the page
around it stays as it is.

### Items

The items, groups, labels, separators, shortcuts and submenus are the
[Dropdown Menu's](/components/dropdown-menu.md#items). They have `menubar` in their classes and
`data-slot`s. Their modifiers are the Dropdown Menu's too (`{{m.item}}`, `{{m.checkboxItem}}`, a
radio group's `{{g.item}}` and a submenu's `{{s.trigger}}`).

### Data attributes

| Part        | Attributes                                                                                                                                                                                                               |
| ----------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| root        | `class="jn-menubar"`, `data-slot="menubar"`, `role="menubar"`, `data-orientation="horizontal"`, `data-test-jn="menubar"`, `data-test-jn-name`                                                                            |
| trigger     | `class="jn-menubar-trigger"`, `data-slot="menubar-trigger"`, `role="menuitem"`, `aria-haspopup`, `aria-expanded`, `data-state`, `data-highlighted`, `data-disabled`, `data-test-jn-part="trigger"`, `data-test-jn-value` |
| content     | `class="jn-menubar-content jn-menu-target"`, `data-slot="menubar-content"`, `role="menu"`, `data-state`, `data-side`, `data-align`, `data-test-jn-part="content"`, `data-test-jn-owner`                                  |
| other parts | as a Dropdown Menu's, with `menubar` for `dropdown-menu`. A checkbox or radio item's indicator `<span>` has no `data-slot`, as upstream's, and a class of its own (`jn-menubar-checkbox-item-indicator`)                 |

## Keyboard interactions

| Key                                      | What it does                                                                    |
| ---------------------------------------- | ------------------------------------------------------------------------------- |
| `Tab`                                    | Moves focus into the menubar, to the trigger last focused (the first, at first) |
| `ArrowRight` (`ArrowLeft` right to left) | On a trigger, moves to the next; in an open menu, opens the next one            |
| `ArrowLeft` (`ArrowRight` right to left) | On a trigger, moves to the previous; in an open menu, opens the previous one    |
| `Home`, `End`                            | On a trigger, moves to the first or last                                        |
| `Space`, `Enter`, `ArrowDown`            | On a trigger, opens its menu on its first item                                  |
| `ArrowDown`, `ArrowUp`                   | In a menu, moves to the next or previous item                                   |
| `Space`, `Enter`                         | On an item, selects it                                                          |
| `ArrowRight` (`ArrowLeft` right to left) | On a submenu's trigger, opens the submenu instead of the next menu              |
| `ArrowLeft` (`ArrowRight` right to left) | In a submenu, closes it and goes back to its trigger                            |
| A letter or digit                        | Moves to the next item whose text starts with what the user typed               |
| `Esc`                                    | Closes the menu, and moves focus back to its trigger                            |

## Accessibility

- It follows the [Menubar](https://www.w3.org/WAI/ARIA/apg/patterns/menubar/) pattern. It is a
  `role="menubar"` whose triggers are `menuitem`s with `aria-haspopup="menu"` and `aria-expanded`.
  The triggers share one tab stop (a roving tabindex). Each menu is a `role="menu"`, and its trigger
  names it.
- When the keys of its trigger open a menu, focus moves to its first item. When the pointer opens
  it, or ArrowLeft and ArrowRight from another menu, focus goes to the menu itself. The arrow keys
  then start from there, as in Radix. When the menu closes, focus goes back to its trigger.
- While a menu is open, the pointer resting on another trigger opens that one.
- Like Radix's menus, its menus are not modal. The page stays as it is, and focus or a press outside
  closes the menu.

## Testing

`MenubarHarness` from `@ember-joinery/test-support` drives a menubar. It finds its menus by the text
of their triggers:

```ts
import { MenubarHarness, pressKey } from '@ember-joinery/test-support'

const menubar = new MenubarHarness()
await menubar.read('menus').should.eql(['File', 'Edit', 'View'])
const file = menubar.menu('File')
await file.openWithKeyboard()
await file.read('highlighted').should.equal('New Tab')
await pressKey('ArrowRight')
await menubar.read('openMenu').should.equal('Edit')
await menubar.menu('Edit').select('Undo')
```

| Member                            | What it is                                           |
| --------------------------------- | ---------------------------------------------------- |
| `triggers`, `menus`               | Its triggers, and their text                         |
| `trigger(label)`                  | The trigger with that text                           |
| `menu(label)`                     | A menu (below)                                       |
| `openMenu`, `isOpen`              | The open menu's name, or `null`; whether one is open |
| `focusedTrigger`, `tabStop`       | The trigger that has focus, and the one Tab lands on |
| `pressEscape()`, `pressOutside()` | Escape, or a press outside it                        |

For its content and items, a menu has a
[Dropdown Menu harness's](/components/dropdown-menu.md#testing) members. These include `items`,
`highlighted`, `isChecked()`, `select()` and `sub()`. A menu also has these:

| Member                          | What it is                                                         |
| ------------------------------- | ------------------------------------------------------------------ |
| `trigger`, `isOpen`             | Its trigger, and its `aria-expanded`                               |
| `isTriggerDisabled`             | Whether its trigger is disabled                                    |
| `open()`, `close()`, `toggle()` | A press on its trigger                                             |
| `openWithKeyboard(key)`         | Focus on its trigger and Enter (Space or ArrowDown)                |
| `hoverTrigger()`                | The pointer resting on its trigger: it opens while another is open |

## Upstream

shadcn/ui's [Menubar](https://ui.shadcn.com/docs/components/radix/menubar), from
`apps/v4/registry/bases/radix/ui/menubar.tsx` at shadcn-ui/ui@8ab2771, in the Nova style, on
Radix's [Menubar](https://www.radix-ui.com/docs/primitives/components/menubar).
