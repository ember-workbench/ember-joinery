# Context Menu

Shows a menu of actions that a right click opens.

<Example @name="context-menu-demo" @title="Context Menu" />

## Installation

```bash
pnpm add @ember-joinery/ember lucide
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add context-menu
```

It also copies the components that it uses: Icon.

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { ContextMenu } from '@ember-joinery/ember'
```

## Usage

`<ContextMenu>` yields its parts:

```gts
import { ContextMenu } from '@ember-joinery/ember'

<template>
  <ContextMenu as |c|>
    <c.Trigger>Right click here</c.Trigger>
    <c.Content>
      <c.Item>Profile</c.Item>
      <c.Item>Billing</c.Item>
      <c.Item>Team</c.Item>
      <c.Item>Subscription</c.Item>
    </c.Content>
  </ContextMenu>
</template>
```

A right click on the trigger opens the content at the pointer, in place of the browser's own menu.
On a phone, a long press also opens it. As in Radix, its state is its own. `@onOpenChange` tells you
when it opens and closes.

## Composition

Use the following composition to build a `ContextMenu`:

```text
ContextMenu
├── c.Trigger (or {{c.trigger}} on your own element)
└── c.Content
    ├── c.Group
    │   ├── c.Label
    │   ├── c.Item
    │   └── c.Item
    ├── c.Separator
    ├── c.Group
    │   ├── c.Label
    │   ├── c.CheckboxItem
    │   └── c.CheckboxItem
    ├── c.Separator
    ├── c.Group
    │   ├── c.Label
    │   └── c.RadioGroup (as |g|)
    │       ├── g.Item
    │       └── g.Item
    └── c.Sub (as |s|)
        ├── s.Trigger
        └── s.Content
            └── c.Group
                ├── c.Item
                └── c.Item
```

## Basic

A simple context menu with a few actions.

<Example @name="context-menu-basic" @title="Basic" />

## Submenu

Use `c.Sub` to nest secondary actions.

<Example @name="context-menu-submenu" @title="Submenu" />

## Shortcuts

Add `c.Shortcut` to show keyboard hints.

<Example @name="context-menu-shortcuts" @title="Shortcuts" />

## Groups

Group related actions and separate them with dividers.

<Example @name="context-menu-groups" @title="Groups" />

## Icons

Combine icons with labels for quick scanning.

<Example @name="context-menu-icons" @title="Icons" />

## Checkboxes

Use `c.CheckboxItem` for toggles.

<Example @name="context-menu-checkboxes" @title="Checkboxes" />

As on ui.shadcn.com, all three items open unchecked and do not toggle. Upstream's example passes
`defaultChecked`, but Radix's checkbox item does not take it. `c.CheckboxItem` takes no
`@defaultChecked` either. Its state is always `@checked`, which `@onCheckedChange` asks you to
change. To make the items toggle, keep each item's state in your own `@tracked` field. The
[Dropdown Menu's checkboxes](/components/dropdown-menu.md#checkboxes) do this.

## Radio

Use `c.RadioGroup`'s items for exclusive choices.

<Example @name="context-menu-radio" @title="Radio" />

## Destructive

Use `@variant="destructive"` to style the menu item as destructive.

<Example @name="context-menu-destructive" @title="Destructive" />

## RTL

Joinery's components get their direction from the nearest `dir` (see
[Direction](/primitives/direction.md)). Right to left, submenus open to the left, and their chevrons
point left. ArrowLeft opens a submenu, and ArrowRight closes it.

<Example @name="context-menu-rtl" @title="RTL" @dir="rtl" />

## API Reference

### ContextMenu

| Argument        | Type                      | Default | What it does                                               |
| --------------- | ------------------------- | ------- | ---------------------------------------------------------- |
| `@onOpenChange` | `(open: boolean) => void` |         | Called with each state the user asks for                   |
| `@modal`        | `boolean`                 | `true`  | Keep focus and the pointer in the menu, and the page inert |
| `@dir`          | `"ltr" \| "rtl"`          |         | The direction, in place of the document's                  |
| `@name`         | `string`                  |         | Its name, for `ContextMenuHarness` (`data-test-jn-name`)   |

It renders an element with `display: contents`. It yields `{ Trigger, Content, Portal, Group,
Label, Item, LinkItem, CheckboxItem, RadioGroup, Separator, Shortcut, Sub, trigger, item,
checkboxItem, isOpen, close }`.

### c.Trigger

It is a `<span>` (`@as` for another tag). A right click on it, or a long press by touch or pen,
opens the menu. Its text is not selectable (`select-none`). With `@disabled`, the browser's own menu
shows there instead. `{{c.trigger}}` makes your own element the trigger, with the Trigger's
classes and data attributes: `<div class="…" {{c.trigger}}>`.

### c.Content

It goes beside the pointer: to its right, level with it, and 2px from it, as in Radix. It flips to
stay in view. It takes `@alignOffset`, `@avoidCollisions`, `@collisionPadding`, `@sticky`,
`@hideWhenDetached`, `@loop`, `@forceMount`, `@as` and the handlers that a
[Dropdown Menu's content](/components/dropdown-menu.md#mcontent) takes.

### Items

The items, groups, labels, separators, shortcuts and submenus are the
[Dropdown Menu's](/components/dropdown-menu.md#items). They use `context-menu` in their classes and
`data-slot`s. Their modifiers are the Dropdown Menu's too (`{{c.item}}`, `{{c.checkboxItem}}`, a
radio group's `{{g.item}}` and a submenu's `{{s.trigger}}`).

### Data attributes

| Part        | Attributes                                                                                                                                                                          |
| ----------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| root        | `data-test-jn="context-menu"`, `data-test-jn-name`                                                                                                                                  |
| trigger     | `class="jn-context-menu-trigger"`, `data-slot="context-menu-trigger"`, `data-state`, `data-disabled`, `data-test-jn-part="trigger"`                                                 |
| content     | `class="jn-context-menu-content jn-menu-target"`, `data-slot="context-menu-content"`, `role="menu"`, `data-state`, `data-side`, `data-test-jn-part="content"`, `data-test-jn-owner` |
| other parts | as a Dropdown Menu's, with `context-menu` for `dropdown-menu`. A checkbox or radio item's indicator `<span>` has no `data-slot`, as upstream's                                      |

## Keyboard interactions

Once it is open, its keys are a [Dropdown Menu's](/components/dropdown-menu.md#keyboard-interactions).
A right click needs no key of its own. The keyboard's context menu key (or Shift+F10) on a focused
trigger sends the same `contextmenu` event.

## Accessibility

- The content is a `role="menu"`, whose items are `menuitem`, `menuitemcheckbox` and
  `menuitemradio`. Nothing names it, as in Radix. To name it, give the Content an `aria-label`.
- When it opens, focus moves to the menu, and the arrow keys start from there. When it closes, focus
  goes back to where it was, unless the user moved focus elsewhere.
- When it is modal (the default), it keeps focus in the menu and the pointer off the page. Until the
  menu closes, the page is inert and does not scroll.
- The trigger keeps iOS Safari's callout (`-webkit-touch-callout: none`) from covering the menu on
  a long press.

## Testing

`ContextMenuHarness` from `@ember-joinery/test-support` drives a context menu:

```ts
import { ContextMenuHarness } from '@ember-joinery/test-support'

const menu = new ContextMenuHarness()
await menu.open({ x: 120, y: 80 }) // a right click there
await menu.read('items').should.eql(['Back', 'Forward', 'Reload'])
await menu.select('Reload')
```

It has a [Dropdown Menu harness's](/components/dropdown-menu.md#testing) members for the content
and its items, with these members to open it:

| Member              | What it is                                                |
| ------------------- | --------------------------------------------------------- |
| `isOpen`            | The trigger's `data-state`                                |
| `open(point?)`      | A right click on the trigger, at `point` or its centre    |
| `longPress(point?)` | A touch (or `{ pointerType: 'pen' }`) held until it opens |
| `close()`           | Escape                                                    |

## Upstream

shadcn/ui's [Context Menu](https://ui.shadcn.com/docs/components/radix/context-menu), from
`apps/v4/registry/bases/radix/ui/context-menu.tsx` at shadcn-ui/ui@8ab2771, in the Nova style,
on Radix's [Context Menu](https://www.radix-ui.com/docs/primitives/components/context-menu).
