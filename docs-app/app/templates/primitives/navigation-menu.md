# Navigation Menu

A site's navigation, as Radix's `NavigationMenu`. It is a `<nav>` of links. Some of them are
triggers that open a panel of more links. The panels show in one viewport that takes the size of
the open panel. It has no styles. The styled [Navigation Menu](/components/navigation-menu.md)
uses it.

<Example @name="navigation-menu-headless" @title="A navigation menu of your own" />

## Usage

```gts
import { NavigationMenu } from '@ember-joinery/primitives/navigation-menu'

<template>
  <NavigationMenu class="my-nav" as |n|>
    <n.List class="my-list">
      <n.Item @value="learn" as |item|>
        <item.Trigger class="my-trigger">Learn</item.Trigger>
        <item.Content class="my-panel">
          <n.Link href="/guides">Guides</n.Link>
        </item.Content>
      </n.Item>
      <n.Item><n.Link href="/blog" @active={{true}}>Blog</n.Link></n.Item>
    </n.List>
    <n.Indicator class="my-arrow" />
    <n.Viewport class="my-viewport" />
  </NavigationMenu>
</template>
```

- **State.** `@value` is the open content: its item's `@value`, or `''` for none. You own it
  with `@onValueChange`, or the menu owns it, from `@defaultValue`. An item without `@value`
  gets an id of its own.
- **Opening.** A click on a trigger opens its content, and another click closes it. When the
  pointer rests on a trigger, the content opens after `@delayDuration` (200ms). It opens at once
  within `@skipDelayDuration` (300ms) after another content closes. When the pointer leaves the
  trigger and its content, the content closes after 150ms. It stays open if the pointer reaches
  the content (or the viewport) first.
- **Viewport.** With a `Viewport`, every content shows in it. The viewport sets
  `--radix-navigation-menu-viewport-width` and `-height` to the size of the open content. Thus
  it can animate as one content replaces another. Each content's `data-motion` is `from-start`
  or `from-end` when it comes in, and `to-start` or `to-end` when it goes out. The direction
  comes from where its trigger is, by the screen's left and right, also right to left. Without a
  viewport, each content shows in its own item, with `data-state`.
- **Indicator.** It renders beside the list, in its track. It is as wide as the open trigger,
  and it moves to that trigger with `left`, `width` and `transform`. Its `data-state` is
  `visible` or `hidden`.
- **Focus.** Tab goes from an open trigger into its content, through a focus proxy after the
  trigger. It goes through the content's links, and out to the next trigger. Shift+Tab comes
  back in at the end. On an open trigger, ArrowDown enters the content (ArrowRight in a vertical
  menu, ArrowLeft right to left). The arrows, Home and End move between the triggers and links
  of the list, and of a content. Escape closes the content and brings focus back to its trigger.
- **Links.** When you select a link, the content that it is in closes, unless its `@onSelect`
  prevents it. `@active` marks the current page. `{{n.link}}` makes your own element a link.

## API

| Argument             | Type                         | Default      | What it does                                         |
| -------------------- | ---------------------------- | ------------ | ---------------------------------------------------- |
| `@value`             | `string`                     |              | The open item's `@value`, or `''`: controlled        |
| `@defaultValue`      | `string`                     | `''`         | The item open at first                               |
| `@onValueChange`     | `(value: string) => void`    |              | Called with each change                              |
| `@delayDuration`     | `number`                     | `200`        | How long the pointer rests before a content opens    |
| `@skipDelayDuration` | `number`                     | `300`        | How long after one closes the next opens at once     |
| `@orientation`       | `"horizontal" \| "vertical"` | `horizontal` | Which way the list runs                              |
| `@dir`               | `"ltr" \| "rtl"`             |              | The direction, when the document's should not decide |
| `@name`              | `string`                     |              | Its name, for `NavigationMenuHarness`                |
| `@as`                | `string`                     | `nav`        | The tag to render                                    |

It yields `{ List, Item, Link, Indicator, Viewport, link, navigationMenu, value, isOpen, setValue
}`. An item yields `{ Trigger, Content, trigger, value, isOpen }`. Joinery does not port Radix's
nested `NavigationMenu.Sub`, because shadcn's component has no part for it.

## Testing

```ts
import { NavigationMenuHarness } from '@ember-joinery/test-support'

const nav = new NavigationMenuHarness()
await nav.item('Learn').open()
await nav.item('Learn').read('links').should.eql(['Guides'])
```

The [Navigation Menu](/components/navigation-menu.md#testing) page lists its members.
