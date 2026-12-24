# Tab Bar

The tab bar of a phone or tablet app, at the bottom of the screen. It has links to the top-level
sections.

shadcn/ui has no Tab Bar. This is Joinery's own, modelled on the tab bar of iOS and iPadOS. It uses
Joinery's tokens. It is navigation, so it is a `<nav>` of links, not a [Tabs](/components/tabs.md)
`tablist`.

<Example @name="tab-bar-demo" @title="Tab Bar" />

## Installation

```bash
pnpm add @ember-joinery/ember lucide
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add tab-bar
```

It also copies the components that it uses: Icon.

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { TabBar } from '@ember-joinery/ember'
```

## Usage

```gts
<TabBar as |bar|>
  <bar.Item @href="/" @current={{true}}>
    <Icon @icon={{House}} /><span>Home</span>
  </bar.Item>
  <LinkTo @route="inbox" {{bar.item}}>
    <Icon @icon={{Inbox}} /><span>Inbox</span>
  </LinkTo>
</TabBar>
```

An item is an icon (an `<svg>`) over a label (a `<span>` with no class). `Item` renders an `<a>`.
`@as` gives it another tag. The `item` modifier makes an element of your own an item, such as a
`LinkTo`. The `active` class that `LinkTo` adds shows it as the current item.

The bar is `position: sticky` at the bottom of its scroll container. It keeps clear of the
device's safe areas (`--jn-safe-bottom`, `--jn-safe-left`, `--jn-safe-right`). Its surface is a
material (see `data-jn-material`), with a soft scroll edge.

## Floating

`@variant="floating"` is a capsule inset from the edges, above the bottom safe area. `Search` is a
round item at the inline end. In a floating bar, it is a capsule of its own. `Accessory` is a strip
above the bar, for a mini player or a status line. The accessory takes no room in the layout. So
give the content enough padding at the bottom.

<Example @name="tab-bar-floating" @title="Floating" />

A floating bar has no scroll edge: a fade does not fit a capsule.

## Badges

`@badge` on an `Item` shows a count (a number or a string) or, with `true`, a dot. `0` and an
empty string show nothing. Assistive technology hears `@badgeLabel`: by default `3 new` for a
count and `New` for a dot.

<Example @name="tab-bar-badges" @title="Badges" />

## Minimize on scroll

With `@minimizeOnScroll={{true}}`, a scroll down of more than 8 pixels minimizes the bar, and a
scroll up restores it. The bar listens to the nearest scroll container around it, or to the
window. When the bar is not inside the scroll container, give the container as `@scrollElement`.
This is the case in an app shell that fills the window.

A minimized bar is 2.75rem tall and hides its labels (assistive technology still reads them). A
minimized floating bar is also as narrow as its icons. Its accessory moves into the row, between the
bar and the search. `@minimized` and `@onMinimizedChange` control the state.

<Example @name="tab-bar-minimize" @title="Minimize on scroll" @block={{true}} />

## Top

`@placement="top"` is the bar of a tablet: a centred capsule below the top safe area
(`--jn-safe-top`). A top bar is always the `floating` variant, and its accessory is below it.

<Example @name="tab-bar-top" @title="Top" />

## In an app shell

Put the bar in the `Footer` of an `AppShell`. Give the footer `@material={{false}}` and
`@scrollEdge="none"`, because the bar is the material. Set `--app-shell-footer-height` on the shell
to the height of the bar. This is `3.0625rem` for `bar`, and `4rem` for `floating` (3.5rem and the
0.5rem gap). The shell adds the bottom safe area.

```gts
<AppShell style="--app-shell-footer-height: 3.0625rem" as |shell|>
  <shell.Main>{{outlet}}</shell.Main>
  <shell.Footer @material={{false}} @scrollEdge="none">
    <TabBar as |bar|>…</TabBar>
  </shell.Footer>
</AppShell>
```

## RTL

Inside an element with `dir="rtl"`, the tab bar lays out from right to left (see
[Direction](/primitives/direction.md)). The first item is on the right. The search is on the left.

## API Reference

| Argument             | Type                           | Default  | What it does                                        |
| -------------------- | ------------------------------ | -------- | --------------------------------------------------- |
| `@label`             | `string`                       | `Tabs`   | The name of the `<nav>` for assistive technology    |
| `@variant`           | `"bar" \| "floating"`          | `bar`    | Attached to the edge, or a capsule                  |
| `@placement`         | `"bottom" \| "top"`            | `bottom` | The edge it sticks to; `top` is always a capsule    |
| `@minimizeOnScroll`  | `boolean`                      | `false`  | Whether a scroll down minimizes it                  |
| `@scrollElement`     | `Element`                      |          | The scroll container to listen to                   |
| `@minimized`         | `boolean`                      |          | Whether it is minimized, controlled                 |
| `@onMinimizedChange` | `(minimized: boolean) => void` |          | Called with each new minimized state                |
| `@name`              | `string`                       |          | Its name, for `TabBarHarness` (`data-test-jn-name`) |

It takes attributes on its `<nav>`. It yields its parts:

| Part        | What it is                                                                         |
| ----------- | ---------------------------------------------------------------------------------- |
| `Item`      | A section: an `<a>`. `@href`, `@current`, `@badge`, `@badgeLabel`, `@as`           |
| `item`      | The modifier for an element of your own. `current=true` sets `aria-current="page"` |
| `Search`    | The search item. `@href` (without it, a `<button>`), `@label`, `@current`, `@as`   |
| `Accessory` | A strip above the bar. `@as`                                                       |

### Data attributes

| Part      | Attribute           | Value                                                 |
| --------- | ------------------- | ----------------------------------------------------- |
| root      | `class`             | `jn-tab-bar`                                          |
| root      | `data-slot`         | `tab-bar`                                             |
| root      | `data-variant`      | `bar` or `floating`                                   |
| root      | `data-placement`    | `bottom` or `top`                                     |
| root      | `data-minimized`    | present while it is minimized                         |
| root      | `data-test-jn`      | `tab-bar`                                             |
| surface   | `class`             | `jn-tab-bar-surface jn-material`                      |
| surface   | `data-material`     | `bar`                                                 |
| surface   | `data-scroll-edge`  | `soft`, in the `bar` variant                          |
| item      | `class`             | `jn-tab-bar-item`                                     |
| item      | `aria-current`      | `page` on the current item                            |
| item      | `data-test-jn-part` | `item`                                                |
| badge     | `class`             | `jn-tab-bar-badge`                                    |
| badge     | `data-dot`          | present on a dot                                      |
| search    | `class`             | `jn-tab-bar-search` (and `jn-material` when floating) |
| accessory | `class`             | `jn-tab-bar-accessory jn-material`                    |

### CSS variables

| Variable                     | Default                              | What it sets                          |
| ---------------------------- | ------------------------------------ | ------------------------------------- |
| `--tab-bar-height`           | `3.0625rem` (`3.5rem` when floating) | The height of the bar                 |
| `--tab-bar-minimized-height` | `2.75rem`                            | The height of a minimized bar         |
| `--tab-bar-gap`              | `0.5rem`                             | The room round a floating bar's parts |

## Keyboard interactions

| Key     | What it does                                  |
| ------- | --------------------------------------------- |
| `Tab`   | Moves focus to the next item, then the search |
| `Enter` | Follows the focused link                      |

The items are links, so each one is a tab stop, as in any navigation.

## Accessibility

- It is a `<nav>` named `Tabs` (`@label`). The current item has `aria-current="page"`. It does
  not use the `tablist` role: its items go to pages.
- Each item is at least 44 by 44 CSS pixels, also when the bar is minimized.
- Assistive technology does not see a badge. It reads `@badgeLabel` in its place.
- The search has an `aria-label` (`Search`).
- A minimized bar hides its labels only visually.
- An item with focus shows a ring. With `prefers-reduced-motion`, the bar changes its height with
  no animation.

## Testing

`TabBarHarness` from `@ember-joinery/test-support` drives a tab bar:

```ts
import { TabBarHarness } from '@ember-joinery/test-support'

const tabs = new TabBarHarness('main') // <TabBar @name="main">
await tabs.read('labels').should.eql(['Home', 'Inbox', 'Settings'])
await tabs.select('Inbox')
await tabs.read('current').should.equal('Inbox')
await tabs.read('badgeOf', 'Inbox').should.equal('3')
```

| Member           | What it is                                                     |
| ---------------- | -------------------------------------------------------------- |
| `label`          | The name of the `<nav>`                                        |
| `labels`         | The label of each item, without its badge                      |
| `current`        | The label of the current item, or `null`                       |
| `items`          | Each item's element                                            |
| `item(label)`    | The item with that label                                       |
| `select(label)`  | Clicks that item                                               |
| `badgeOf(label)` | The text of that item's badge: `''` for a dot, `null` for none |
| `isMinimized`    | Whether it is minimized                                        |
| `variant`        | `bar` or `floating`                                            |
| `placement`      | `bottom` or `top`                                              |
| `search`         | The search item's element, or `null`                           |
| `accessory`      | The accessory's element, or `null`                             |
