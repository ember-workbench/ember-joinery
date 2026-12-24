# Title Bar

The bar at the top of a window: the title, the window's controls, and a toolbar.

shadcn/ui has no Title Bar. This is Joinery's own: the macOS window toolbar in the web's terms. It
is for a macOS style application shell and for a desktop PWA with the Window Controls Overlay. It is
also for an Electron or Tauri app with a hidden native title bar. It uses the theme's tokens only.

<Example @name="title-bar-demo" @title="Title Bar" />

## Installation

```bash
pnpm add @ember-joinery/ember
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add title-bar
```

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { TitleBar } from '@ember-joinery/ember'
```

## Usage

```gts
<TitleBar @controls="start" as |bar|>
  <bar.Leading>
    <Button @variant="ghost" @size="icon-sm" aria-label="Back">…</Button>
  </bar.Leading>
  <bar.Title @subtitle="3 messages">Inbox</bar.Title>
  <bar.Trailing>
    <Input type="search" aria-label="Search" />
  </bar.Trailing>
</TitleBar>
```

The bar is a `<header>`. `Leading` is at the inline start, then `Title`, then `Center`, and
`Trailing` is at the inline end. Render only the parts that the window has. The title is an `<h1>`.
For a window inside a page, `@as` changes the tag (`<bar.Title @as="h2">`).

## Variants

`@variant` follows the macOS toolbar styles. `unified` (the default) is one row 3.25rem tall.
`unified-compact` is one row 2.375rem tall with smaller insets. `expanded` puts the `Toolbar`
part in a row of its own under the title row.

<Example @name="title-bar-variants" @title="Variants" />

## With a toolbar

Put a `Toolbar` in a part. It keeps its one tab stop and its arrow keys. A search
[Input](/components/input.md) goes in `Trailing`.

<Example @name="title-bar-toolbar" @title="Toolbar and search" />

## Drag region

The bar has `app-region: drag` (and `-webkit-app-region: drag`), so the user moves an Electron
or Tauri window with it. Each interactive descendant (`button`, `a`, `input`, `select`, `textarea`,
`[role="button"]`, `[tabindex]`) has `no-drag`. Each part or element that you mark `data-no-drag`
also has it. `@draggable={{false}}` turns the drag region off. A browser tab ignores the property.

## Window controls

A real app uses the native window controls. `@controls` keeps room for them:

- `none` (the default): no room.
- `start`: the macOS traffic lights. The bar pads its inline start by
  `--jn-window-controls-inset`. While that token is `0px`, the bar uses 78px.
- `overlay`: the Window Controls Overlay of an installed desktop PWA. The bar takes its place
  and its size from the `--jn-titlebar-x`, `--jn-titlebar-y`, `--jn-titlebar-width` and
  `--jn-titlebar-height` tokens. In a browser tab it has the full width and its own height.

`TrafficLights` draws three decorative circles for a mock window in a document or a marketing
page. Do not use it in a real app.

<Example @name="title-bar-controls" @title="Window controls" />

## Inactive

The bar listens to the window's `blur` and `focus` events. While the window has no focus, the bar
has `data-inactive`. Its text is muted, and the mock controls lose their colours.
`@inactive={{true}}` forces the inactive look, and `@inactive={{false}}` forces the active look,
for a mock window and for tests. A bar in an inactive [Window Frame](/components/window-frame.md)
has the inactive look too.

## Material

The bar is a material: `jn-material` with `data-material="bar"`, so it becomes glass where the app
asks for it. `@scrollEdge` sets what the bar draws where content scrolls under it. The values are
`hard` (the default, a line), `soft` (a fade) or `none`. It keeps clear of `--jn-safe-top`.

## RTL

Inside an element with `dir="rtl"`, the title bar lays out from right to left (see
[Direction](/primitives/direction.md)). `Leading` and the room for the controls are on the right.

## API Reference

| Argument      | Type                                           | Default   | What it does                                          |
| ------------- | ---------------------------------------------- | --------- | ----------------------------------------------------- |
| `@variant`    | `"unified" \| "unified-compact" \| "expanded"` | `unified` | The layout and the height of the row                  |
| `@controls`   | `"none" \| "start" \| "overlay"`               | `none`    | The room for the window's own controls                |
| `@draggable`  | `boolean`                                      | `true`    | Whether the bar is a drag region                      |
| `@inactive`   | `boolean`                                      |           | Forces the inactive or the active look                |
| `@scrollEdge` | `"hard" \| "soft" \| "none"`                   | `hard`    | What it draws where content scrolls under it          |
| `@name`       | `string`                                       |           | Its name, for `TitleBarHarness` (`data-test-jn-name`) |

It takes attributes on its `<header>`. It yields these parts:

| Part            | Element              | What it is                                                      |
| --------------- | -------------------- | --------------------------------------------------------------- |
| `Leading`       | `<div>`              | The inline start: a sidebar toggle, back and forward            |
| `Title`         | `<h1>`, or `@as`     | The title; `@subtitle` adds a second line                       |
| `Center`        | `<div>`              | The middle: the main controls, or the tabs of a settings window |
| `Trailing`      | `<div>`              | The inline end: search, share                                   |
| `Toolbar`       | `<div>`              | A row of its own under the title row, for `expanded`            |
| `TrafficLights` | `<span aria-hidden>` | Decorative window controls for a mock window                    |

### Data attributes

| Part            | Attribute                  | Value                                                                                      |
| --------------- | -------------------------- | ------------------------------------------------------------------------------------------ |
| root            | `class`                    | `jn-material`                                                                              |
| root            | `data-jn-title-bar`        | present                                                                                    |
| root            | `data-material`            | `bar`                                                                                      |
| root            | `data-scroll-edge`         | `hard` or `soft`; absent for `none`                                                        |
| root            | `data-variant`             | its `@variant`                                                                             |
| root            | `data-controls`            | its `@controls`                                                                            |
| root            | `data-draggable`           | present while it is a drag region                                                          |
| root            | `data-inactive`            | present while it has the inactive look                                                     |
| root            | `data-test-jn`             | `title-bar`                                                                                |
| root            | `data-test-jn-wrapper`     | present: it wraps your content                                                             |
| each part       | `data-jn-title-bar-<part>` | present: `leading`, `title`, `subtitle`, `center`, `trailing`, `toolbar`, `traffic-lights` |
| a part of yours | `data-no-drag`             | set it to take the part from the drag region                                               |

### CSS variables

| Variable                     | Default                       | What it sets                                       |
| ---------------------------- | ----------------------------- | -------------------------------------------------- |
| `--title-bar-height`         | `3.25rem`, `2.375rem` compact | The height of the title row                        |
| `--title-bar-inset`          | `0.75rem`, `0.5rem` compact   | The inline padding                                 |
| `--title-bar-close-color`    | `var(--destructive)`          | The first mock control                             |
| `--title-bar-minimize-color` | a yellow                      | The second mock control                            |
| `--title-bar-zoom-color`     | a green                       | The third mock control                             |
| `--jn-window-controls-inset` | `0px` (78px is used)          | The room for the controls with `@controls="start"` |
| `--jn-titlebar-*`            | the title bar area            | The place and size with `@controls="overlay"`      |
| `--jn-safe-top`              | the safe area                 | The padding over the row                           |

## Keyboard interactions

The bar itself takes no focus and has no keys. `Tab` moves through the controls that you put
in it. A `Toolbar` in a part keeps its own keys.

## Accessibility

- The bar is a `<header>`. At the top level of the page it is the banner landmark. In a
  `<section>`, such as a [Window Frame](/components/window-frame.md), it is not a landmark.
- The title is a heading. Use `@as` to give it the level that the page needs. To name the window,
  give its `id` to the Window Frame's `@titleId`.
- In an [App Shell](/components/app-shell.md)'s header, make the region a `<div>`
  (`<shell.Header @as="div">`). The bar is the `<header>`. Two banners, one in the other, fail
  an accessibility audit.
- `TrafficLights` is decorative and has `aria-hidden="true"`.
- The inactive look keeps the theme's `--muted-foreground` text colour, which has enough
  contrast.

## Testing

`TitleBarHarness` from `@ember-joinery/test-support` reads a title bar:

```ts
import { TitleBarHarness } from '@ember-joinery/test-support'

const bar = new TitleBarHarness('main') // <TitleBar @name="main">
await bar.read('title').should.equal('Inbox')
await bar.read('variant').should.equal('unified')
await bar.read('isInactive').should.be.false()
```

| Member          | What it is                                 |
| --------------- | ------------------------------------------ |
| `title`         | The title's text, or `''`                  |
| `subtitle`      | The subtitle's text, or `''`               |
| `variant`       | `unified`, `unified-compact` or `expanded` |
| `controls`      | `none`, `start` or `overlay`               |
| `isInactive`    | Whether it has the inactive look           |
| `isDraggable`   | Whether it is a drag region                |
| `titleElement`  | The title's element                        |
| `leading`       | The `Leading` part, or `null`              |
| `center`        | The `Center` part, or `null`               |
| `trailing`      | The `Trailing` part, or `null`             |
| `toolbar`       | The `Toolbar` row part, or `null`          |
| `trafficLights` | The `TrafficLights` part, or `null`        |

A component in a part has a harness of its own: `bar.find(ToolbarHarness)`.
