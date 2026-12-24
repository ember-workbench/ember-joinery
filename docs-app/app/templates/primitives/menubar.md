# Menubar

A row of menus, as Radix's `Menubar` and a desktop app's menu bar. It is a `role="menubar"`
whose triggers share one tab stop. Each menu has a [Dropdown
Menu's](/primitives/dropdown-menu.md) content and items. It has no styles. The styled
[Menubar](/components/menubar.md) uses it.

<Example @name="menubar-headless" @title="A menubar of your own" />

## Usage

```gts
import { Menubar } from '@ember-joinery/primitives/menubar'

<template>
  <Menubar @value={{this.open}} @onValueChange={{this.setOpen}} class="my-bar" as |bar|>
    <bar.Menu @value="file" as |m|>
      <m.Trigger class="my-trigger">File</m.Trigger>
      <m.Content @align="start" @sideOffset={{4}} class="my-menu">
        <m.Item @onSelect={{this.newTab}}>New Tab</m.Item>
        <m.Separator />
        <m.Sub as |s|>
          <s.Trigger>Share</s.Trigger>
          <s.Content class="my-menu"><m.Item>Email link</m.Item></s.Content>
        </m.Sub>
      </m.Content>
    </bar.Menu>
    <bar.Menu @value="edit" as |m|>
      <m.Trigger class="my-trigger">Edit</m.Trigger>
      <m.Content class="my-menu"><m.Item>Undo</m.Item></m.Content>
    </bar.Menu>
  </Menubar>
</template>
```

- **State.** `@value` is the open menu: the menu's `@value`, or `''` for none. You own it with
  `@onValueChange`, or the menubar owns it, from `@defaultValue`. A menu without `@value` gets
  an id of its own. It yields `value` and `close`. Each menu yields `value`, `isOpen`, `open`
  and `close`.
- **Triggers.** Each is a `<button>`, a `role="menuitem"` with `aria-haspopup="menu"`. They
  share one tab stop. The arrow keys, Home and End move between them. The arrows go round,
  unless `@loop` is `false`, and flip right to left. A press, Enter, Space or ArrowDown opens a
  menu.
- **Menus.** Each content is a Dropdown Menu's, not modal. It has its items, checkbox and radio
  items, groups, labels, separators and submenus, with the same arguments and modifiers. While
  one is open, ArrowLeft and ArrowRight open the menu beside it. On a submenu's trigger, the
  arrow that points into the submenu opens the submenu instead. While a menu is open, the
  pointer on another trigger opens that menu.
- **Focus.** When the keys of its trigger open a menu, focus moves to its first item. When the
  pointer or the arrows open it, focus stays on the menu itself, as in Radix. Escape closes it
  and brings focus back to its trigger. A press or focus outside closes it and leaves focus
  where it went.
- **Placement.** Below its trigger, at its start, touching it. These are Radix's defaults, and
  the content's Popper arguments change them.
- **Styles.** Its custom properties are `--radix-menubar-content-transform-origin` and the rest.
  They are a dropdown menu's, with `menubar` in their names.

## API

| Argument         | Type                      | Default | What it does                                         |
| ---------------- | ------------------------- | ------- | ---------------------------------------------------- |
| `@value`         | `string`                  |         | The open menu's `@value`, or `''`: controlled        |
| `@defaultValue`  | `string`                  | `''`    | The menu open at first                               |
| `@onValueChange` | `(value: string) => void` |         | Called with each change                              |
| `@loop`          | `boolean`                 | `true`  | The arrow keys go round                              |
| `@dir`           | `"ltr" \| "rtl"`          |         | The direction, when the document's should not decide |
| `@name`          | `string`                  |         | Its name, for `MenubarHarness` (`data-test-jn-name`) |
| `@as`            | `string`                  | `div`   | The tag to render                                    |

It yields `{ Menu, value, close }`. A menu yields `{ Trigger, Content, Portal, Group, Label,
Item, LinkItem, CheckboxItem, RadioGroup, Separator, Sub, Arrow, trigger, item, checkboxItem,
group, label, separator, arrow, menu, value, isOpen, open, close }`. `{{m.trigger}}` makes your
own element its trigger.

## Testing

```ts
import { MenubarHarness } from '@ember-joinery/test-support'

const menubar = new MenubarHarness()
await menubar.menu('File').openWithKeyboard()
await menubar.read('openMenu').should.equal('File')
```

The [Menubar](/components/menubar.md#testing) page lists its members.
