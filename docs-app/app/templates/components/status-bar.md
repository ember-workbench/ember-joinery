# Status Bar

The bar at the bottom of a window: short, muted text about the state of the document.

shadcn/ui has no Status Bar. This is Joinery's own. It is 1.5rem tall, with 0.75rem muted text,
in the theme's tokens.

<Example @name="status-bar-demo" @title="Status Bar" />

## Installation

```bash
pnpm add @ember-joinery/ember
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add status-bar
```

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { StatusBar } from '@ember-joinery/ember'
```

## Usage

```gts
<StatusBar as |bar|>
  <bar.Leading>
    <bar.Item>main</bar.Item>
    <bar.Item @live={{true}}>{{this.message}}</bar.Item>
  </bar.Leading>
  <bar.Trailing>
    <bar.Item>Line 12, Column 4</bar.Item>
  </bar.Trailing>
</StatusBar>
```

The bar is a `<footer>`. `Leading`, `Center` and `Trailing` are its thirds, and `Item` is one
piece of status. Render only the parts that the window has.

## Live items

`<bar.Item @live={{true}}>` renders `role="status"`, a polite live region. Assistive technology
announces a change of its text, such as "Saved". Assistive technology does not always announce a
live region that is new in the page. So render the live item from the start. Then change its text.
The first example above has one.

## Material

The bar is a material: `jn-material` with `data-material="bar"`. Its line is at its top
(`data-scroll-edge-side="top"`). Pass `data-scroll-edge="soft"` for a fade, or
`data-scroll-edge="none"` for no edge. It keeps clear of `--jn-safe-bottom`.

## RTL

Inside an element with `dir="rtl"`, the bar lays out from right to left (see
[Direction](/primitives/direction.md)). `Leading` is on the right.

## API Reference

| Argument | Type     | Default | What it does                                           |
| -------- | -------- | ------- | ------------------------------------------------------ |
| `@name`  | `string` |         | Its name, for `StatusBarHarness` (`data-test-jn-name`) |

It takes attributes on its `<footer>`. It yields these parts:

| Part       | Argument | What it is                                               |
| ---------- | -------- | -------------------------------------------------------- |
| `Leading`  |          | The inline start                                         |
| `Center`   |          | The middle                                               |
| `Trailing` |          | The inline end                                           |
| `Item`     | `@live`  | One piece of status; `@live={{true}}` is `role="status"` |

### Data attributes

| Part      | Attribute                   | Value                                            |
| --------- | --------------------------- | ------------------------------------------------ |
| root      | `class`                     | `jn-material`                                    |
| root      | `data-jn-status-bar`        | present                                          |
| root      | `data-material`             | `bar`                                            |
| root      | `data-scroll-edge`          | `hard`                                           |
| root      | `data-scroll-edge-side`     | `top`                                            |
| root      | `data-test-jn`              | `status-bar`                                     |
| root      | `data-test-jn-wrapper`      | present: it wraps your content                   |
| each part | `data-jn-status-bar-<part>` | present: `leading`, `center`, `trailing`, `item` |
| item      | `role`                      | `status` while `@live`                           |

### CSS variables

| Variable              | Default       | What it sets              |
| --------------------- | ------------- | ------------------------- |
| `--status-bar-height` | `1.5rem`      | The height of the bar     |
| `--jn-safe-bottom`    | the safe area | The padding under the row |

## Keyboard interactions

The bar itself takes no focus and has no keys. `Tab` moves through the controls that you put
in it.

## Accessibility

- The bar is a `<footer>`. At the top level of the page it is the content information landmark.
  In a `<section>`, such as a [Window Frame](/components/window-frame.md), it is not a landmark.
- A live item is a polite live region: it does not interrupt the user.
- The text is the theme's `--muted-foreground`, which has enough contrast.

## Testing

`StatusBarHarness` from `@ember-joinery/test-support` reads a status bar:

```ts
import { StatusBarHarness } from '@ember-joinery/test-support'

const bar = new StatusBarHarness('status') // <StatusBar @name="status">
await bar.read('items').should.eql(['main', 'Saved'])
await bar.read('liveText').should.equal('Saved')
```

| Member         | What it is                          |
| -------------- | ----------------------------------- |
| `items`        | Each item's text, in order          |
| `itemElements` | Each item's element, in order       |
| `liveText`     | The text of its live items, or `''` |
| `leading`      | The `Leading` part, or `null`       |
| `center`       | The `Center` part, or `null`        |
| `trailing`     | The `Trailing` part, or `null`      |
