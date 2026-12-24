# Navigation Menu

A collection of links for website navigation.

<Example @name="navigation-menu-demo" @title="Navigation Menu" @previewClass="h-96" @overflow="visible" />

## Installation

```bash
pnpm add @ember-joinery/ember lucide
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add navigation-menu
```

It also copies the components that it uses: Icon.

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { NavigationMenu } from '@ember-joinery/ember'
```

## Usage

`<NavigationMenu>` yields its parts, and an item yields its trigger and content:

```gts
import { NavigationMenu } from '@ember-joinery/ember'

<template>
  <NavigationMenu as |n|>
    <n.List>
      <n.Item as |item|>
        <item.Trigger>Item One</item.Trigger>
        <item.Content>
          <n.Link href="/docs">Link</n.Link>
        </item.Content>
      </n.Item>
    </n.List>
  </NavigationMenu>
</template>
```

A trigger opens its content on a click, or when the pointer rests on it for a moment. It opens at
once when another content was open a moment before. The content closes when the pointer leaves the
trigger and the content.

The contents show in one viewport below the list. The viewport takes the size of the open content.
It animates as one content replaces another. The new content slides in from the side of the trigger
that it replaces. `@viewport={{false}}` puts each content below its own trigger instead.

`@value` is the open content: its item's `@value`, or `''` for none. The menu keeps its own value,
or you control it with `@onValueChange`.

## Composition

Use the following composition to build a `NavigationMenu`:

```text
NavigationMenu (as |n|)
├── n.List
│   ├── n.Item (as |item|)
│   │   ├── item.Trigger
│   │   └── item.Content
│   │       ├── n.Link
│   │       └── n.Link
│   └── n.Item
│       └── n.Link
├── n.Indicator
└── n.Viewport (with @viewport={{false}})
```

## Link Component

Upstream composes a custom link component, such as Next.js's `Link`, with `asChild`. In Ember,
`n.Link` is already an `<a>` (give it `href`). `{{n.link}}` makes your own element a link, such as
`LinkTo`. `navigationMenuTriggerStyle()` gives a link the trigger's look:

```gts
import { LinkTo } from '@ember/routing'
import { NavigationMenu, navigationMenuTriggerStyle } from '@ember-joinery/ember'

<template>
  <NavigationMenu as |n|>
    <n.List>
      <n.Item>
        <LinkTo @route="docs" class={{(navigationMenuTriggerStyle)}} {{n.link}}>
          Documentation
        </LinkTo>
      </n.Item>
    </n.List>
  </NavigationMenu>
</template>
```

Upstream merges the two looks with tailwind-merge. Where they conflict, the trigger's look overrides
the link's. For example, in Nova the padding is the trigger's 10px by 6px, not the link's 8px all
round. Joinery's styles do the same for an element with both classes.

## RTL

Joinery's components get their direction from the nearest `dir` (see
[Direction](/primitives/direction.md)). Right to left, ArrowLeft moves to the next trigger or link.
The viewport starts at the right. The contents slide in from the side that their triggers are on.

<Example @name="navigation-menu-rtl" @title="RTL" @dir="rtl" @previewClass="h-96" @overflow="visible" />

## API Reference

### NavigationMenu

| Argument             | Type                         | Default      | What it does                                                       |
| -------------------- | ---------------------------- | ------------ | ------------------------------------------------------------------ |
| `@value`             | `string`                     |              | The open item's `@value`, or `''`: controlled                      |
| `@defaultValue`      | `string`                     | `''`         | The item open at first, uncontrolled                               |
| `@onValueChange`     | `(value: string) => void`    |              | Called with each item the user opens, and `''` when it closes      |
| `@viewport`          | `boolean`                    | `true`       | Show the contents in one viewport below the list                   |
| `@delayDuration`     | `number`                     | `200`        | How long the pointer rests on a trigger before it opens, in ms     |
| `@skipDelayDuration` | `number`                     | `300`        | How long after one closes that another opens without the delay, ms |
| `@orientation`       | `"horizontal" \| "vertical"` | `horizontal` | Which way the list runs (and which arrow enters a content)         |
| `@dir`               | `"ltr" \| "rtl"`             |              | The direction, when the document's should not decide               |
| `@name`              | `string`                     |              | Its name, for `NavigationMenuHarness` (`data-test-jn-name`)        |
| `@as`                | `string`                     | `nav`        | The tag to render                                                  |

It renders a `<nav aria-label="Main">`. Where a page has more than one, give it an `aria-label` of
your own. It yields `{ List, Item, Link, Indicator, Viewport, link, value, isOpen, setValue }`.

### n.List and n.Item

The list is a `<ul>` (in a `<div>` that holds the indicator). An item is an `<li>`. `@value` names
an item for the menu's `@value` (an id of its own without it). An item yields
`{ Trigger, Content, trigger, value, isOpen }`.

### item.Trigger

A `<button>` (`@as` for another tag) with a chevron after its text. The chevron turns while the
content is open, and `@icon` replaces it. `@disabled` keeps the trigger shut. `{{item.trigger}}`
makes your own element the trigger, with the Trigger's classes and attributes (the chevron is
yours). When the content opens, the item puts the focus proxy and `aria-owns` after your element, as
with the Trigger. So keep your element the item's only element besides its content.

### item.Content

The content, in the viewport (or below its trigger, without one). It takes `@forceMount`, `@as`
and the handlers `@onEscapeKeyDown`, `@onPointerDownOutside`, `@onFocusOutside` and
`@onInteractOutside`, whose `preventDefault()` keeps it open.

### n.Link

An `<a>` (`@as` for another tag). `@active` marks the current page (`data-active`,
`aria-current="page"`). When the user selects the link, it calls `@onSelect` with a cancelable
event. `preventDefault()` keeps open the content that holds the link. `{{n.link}}` makes your own
element a link, styled as one: `<LinkTo @route="docs" {{n.link active=true}}>`.

### navigationMenuTriggerStyle

`navigationMenuTriggerStyle()` returns the trigger's classes, for a link with a trigger's look,
as upstream's function does.

### n.Indicator

A small arrow under the open trigger, as wide as the trigger. It moves along to the open trigger.
`data-state` is `visible` while a content is open. `@forceMount` keeps it rendered.

### n.Viewport

The panel the contents show in, below the list, sized to the open one. The menu renders one
itself; with `@viewport={{false}}`, `<n.Viewport />` places one where you put it, as upstream's
`NavigationMenuViewport`. `@forceMount` keeps it rendered while nothing is open.

### Data attributes

| Part      | Attributes                                                                                                                                                          |
| --------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| root      | `class="jn-navigation-menu group/navigation-menu"`, `data-slot="navigation-menu"`, `data-viewport`, `data-orientation`, `data-test-jn="navigation-menu"`            |
| list      | `class="jn-navigation-menu-list group"`, `data-slot="navigation-menu-list"`, `data-orientation`, `data-test-jn-part="list"`                                         |
| item      | `class="jn-navigation-menu-item"`, `data-slot="navigation-menu-item"`, `data-test-jn-part="item"`, `data-test-jn-value`                                             |
| trigger   | `class="jn-navigation-menu-trigger …"`, `data-slot="navigation-menu-trigger"`, `aria-expanded`, `aria-controls`, `data-state`, `data-disabled`, `data-test-jn-part` |
| content   | `class="jn-navigation-menu-content"`, `data-slot="navigation-menu-content"`, `data-motion`, `data-orientation`, `data-state` (without a viewport)                   |
| viewport  | `class="jn-navigation-menu-viewport"`, `data-slot="navigation-menu-viewport"`, `data-state`, `--radix-navigation-menu-viewport-width` and `-height`                 |
| link      | `class="jn-navigation-menu-link"`, `data-slot="navigation-menu-link"`, `data-active`, `aria-current`, `data-test-jn-part="link"`                                    |
| indicator | `class="jn-navigation-menu-indicator"`, `data-slot="navigation-menu-indicator"`, `data-state`, `aria-hidden`                                                        |

As one content replaces another, `data-motion` is `from-start` or `from-end` on the incoming
content. It is `to-start` or `to-end` on the outgoing one.

## Keyboard interactions

| Key                       | What it does                                                                 |
| ------------------------- | ---------------------------------------------------------------------------- |
| `Space`, `Enter`          | On a trigger, opens its content, or closes it                                |
| `Tab`                     | From an open trigger into its content's links, and from the last on out      |
| `ArrowDown`               | On an open trigger, moves into its content (`ArrowRight` in a vertical menu) |
| `ArrowRight`, `ArrowLeft` | Moves to the next or previous trigger or link (swapped right to left)        |
| `ArrowDown`, `ArrowUp`    | Moves to the next or previous trigger or link, and between a content's links |
| `Home`, `End`             | Moves to the first or last trigger or link                                   |
| `Esc`                     | Closes the open content, and moves focus back to its trigger                 |

## Accessibility

- It is a `<nav>` landmark of links, as Radix's is, not a menu. Its triggers are buttons with
  `aria-expanded` and `aria-controls`. Each trigger names its content.
- With a viewport, the contents render after the list. An `aria-owns` after the open trigger puts
  its content there for assistive technology. Tab goes from the trigger into the content. From its
  last link, Tab goes on to the next trigger.
- Radix marks the focus proxy that sends Tab into the content `aria-hidden`. Axe reports this as a
  focusable element hidden from assistive technology. Joinery leaves that attribute off. The proxy
  is empty, and moves focus on as soon as it gets it.
- Escape, a press outside or focus leaving the menu closes the open content.

## Testing

`NavigationMenuHarness` from `@ember-joinery/test-support` drives a navigation menu. It finds items
by their triggers' text, and links by their own text:

```ts
import { NavigationMenuHarness, tab } from '@ember-joinery/test-support'

const nav = new NavigationMenuHarness()
const start = nav.item('Getting started')
await start.openWithKeyboard()
await tab()
await nav.read('focused').should.equal('Introduction')
await start.select('Introduction')
await start.read('isOpen').should.be.false()
```

| Member                                  | What it is                                                |
| --------------------------------------- | --------------------------------------------------------- |
| `list`, `triggers`, `triggerLabels`     | Its list, its triggers, and their text                    |
| `listLinkElements`, `listLinks`         | The list's own links (not a content's), and their text    |
| `trigger(label)`, `listLink(label)`     | The trigger, or the list's link, with that text           |
| `item(label)`                           | An item (below)                                           |
| `openItem`, `isOpen`, `open`            | The open item's name, whether one is open, and the item   |
| `viewport`, `viewportSize`, `indicator` | The viewport, its size, and the indicator, while rendered |
| `focused`                               | The text of the trigger or link that has focus            |
| `pressEscape()`, `pressOutside()`       | Escape, or a press outside it                             |

An item has `trigger`, `value`, `isOpen`, `content`, `label`, `motion`, `links`, `linkElements` and
`link(label)`. The last one finds a link by its text. For a link with a title and a description, the
start of the text is enough. An item acts with `open()`, `close()`, `toggle()` (a click), `hover()`,
`unhover()`, `openWithKeyboard()` and `select(label)`.

## Upstream

shadcn/ui's [Navigation Menu](https://ui.shadcn.com/docs/components/radix/navigation-menu), from
`apps/v4/registry/bases/radix/ui/navigation-menu.tsx` at shadcn-ui/ui@8ab2771, in the Nova
style, on Radix's
[Navigation Menu](https://www.radix-ui.com/docs/primitives/components/navigation-menu).
