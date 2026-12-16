# Inspector

A pane after the content it inspects, for the details of what the user selected. A narrow
inspector shows the pane in a sheet. Two breakpoints give three layouts.

shadcn/ui has no Inspector: this is Joinery's own, with SwiftUI's `.inspector(isPresented:)` as its
model. In a narrow layout the pane is Joinery's [Sheet](/components/sheet.md).

<Example @name="inspector-demo" @title="Inspector" />

## Installation

```bash
pnpm add @ember-joinery/ember lucide
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add inspector
```

It also copies the components that it uses: Button, Icon and Sheet.

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { Inspector } from '@ember-joinery/ember'
```

## Usage

```gts
<Inspector as |inspector|>
  <inspector.Content>
    <inspector.Trigger />
    …
  </inspector.Content>
  <inspector.Pane as |pane|>
    <pane.Header><pane.Title>Details</pane.Title></pane.Header>
    <pane.Body>…</pane.Body>
  </inspector.Pane>
</Inspector>
```

The inspector fills its parent (`width: 100%`, `height: 100%`). `Content` holds what it inspects,
and `Pane` is an `<aside>` after it. The pane is open at the start. Control it with `@open` and
`@onOpenChange`, or give `@defaultOpen`. `Trigger` is a button that opens and closes the pane. The
inspector also yields `open`, `setOpen`, `toggle` and `isCompact`.

## Width

The pane is `--inspector-width` wide (18rem). Set the variable on the inspector or on an element
around it. `@defaultWidth` sets a first width in pixels, between `@minWidth` and `@maxWidth`.
`@resizable={{true}}` adds a separator before the pane that a pointer drags and the arrow keys
move.

<Example @name="inspector-resizable" @title="Resizable" />

## Compact

An inspector narrower than `@compactBreakpoint` shows the pane in a sheet, closed at the start. The
default breakpoint is 768 pixels. The inspector measures its own width, not the width of the window.
The sheet comes from the bottom, or from the inline end with `@compactSide="right"`. It has the name
of the pane (`@label`). The sheet keeps an open state of its own: `@open` and `@onOpenChange` are
for the wide layout.

<Example @name="inspector-compact" @title="Compact" />

## Breakpoints

An inspector has a layout from two breakpoints, as Material's window size classes:

- `compact`: narrower than `@compactBreakpoint`. The pane is a sheet from `@compactSide`.
- `medium`: from `@compactBreakpoint` to `@expandedBreakpoint`. The pane is a sheet from the inline
  end, as Material's side sheet.
- `expanded`: from `@expandedBreakpoint`. The pane is beside the content.

By default, `@expandedBreakpoint` is `@compactBreakpoint`, so an inspector has no medium layout. The
inspector yields its `layout`. It calls `@onLayoutChange` with its first layout, then with each new
layout. The two sheets share one open state, and it is closed at the start. A new layout keeps the
content in the page.

While the pane is a sheet, show its main facts in the content, for example as chips. A chip calls
`inspector.setOpen` with `true` to open the sheet. In the example, the frame's 375, 768 and 1440
pixel viewports show the three layouts.

<Example @name="inspector-breakpoints" @title="Breakpoints" />

shadcn/ui has one breakpoint: its Sidebar is a sheet below 768 pixels (`useIsMobile`). It has no
second breakpoint. ember-primitives has no breakpoints. So the breakpoints use the arguments of the
Compact section.

## Keyboard shortcut

`@keyboardShortcut="i"` toggles the pane with Ctrl+Alt+I, or ⌘⌥I on a Mac. It has no shortcut by
default.

## Persistence

The inspector saves its open state and its width in a cookie each time the user changes one. Set the
name of the cookie with `@cookieName` (default `inspector_state`), or give `false` for no cookie.
Read the cookie with `inspectorStateFromCookie()`. Then give its values back:

```gts
import { Inspector, inspectorStateFromCookie } from '@ember-joinery/ember'

const saved = inspectorStateFromCookie()

<template>
  <Inspector @defaultOpen={{saved.open}} @defaultWidth={{saved.width}} as |inspector|>
    …
  </Inspector>
</template>
```

## Toolbar

On the iPhone Duo outer screen, a inspector can render the shell rail at the right, as
[AppShell](/components/app-shell.md#toolbar) does. `@toolbar` is `off` by default, because the inspector does not know if it fills the screen. Set `@toolbar="auto"` when it is the app's frame. The `Trigger` can go in the rail. Put the app's controls in
`Toolbar` and hide them in their usual place with `hasToolbar`. A page's
`<ShellToolbarItems>` go into the rail.

## RTL

Inside an element with `dir="rtl"` (see [Direction](/primitives/direction.md)), the pane is on the
left. The arrow keys on the separator swap.

## API Reference

| Argument              | Type                      | Default              | What it does                                                  |
| --------------------- | ------------------------- | -------------------- | ------------------------------------------------------------- |
| `@open`               | `boolean`                 |                      | Whether the pane is open, controlled                          |
| `@defaultOpen`        | `boolean`                 | `true`               | Whether it is open at the start, uncontrolled                 |
| `@onOpenChange`       | `(open: boolean) => void` |                      | Called with each change in the wide layout                    |
| `@defaultWidth`       | `number`                  |                      | The pane's first width in pixels                              |
| `@minWidth`           | `number`                  | `240`                | Its smallest width in pixels                                  |
| `@maxWidth`           | `number`                  | `480`                | Its largest width in pixels                                   |
| `@resizable`          | `boolean`                 | `false`              | Whether it has a separator that resizes it                    |
| `@compactBreakpoint`  | `number`                  | `768`                | The width in pixels below which the pane is a sheet           |
| `@expandedBreakpoint` | `number`                  | `@compactBreakpoint` | The width in pixels from which the pane is beside the content |
| `@onLayoutChange`     | `(layout) => void`        |                      | Called with the first and each new layout                     |
| `@compactSide`        | `"bottom" \| "right"`     | `bottom`             | The edge the sheet of a compact inspector comes from          |
| `@keyboardShortcut`   | `string \| false`         | `false`              | The key that toggles it with Ctrl/⌘ and Alt                   |
| `@cookieName`         | `string \| false`         | `inspector_state`    | The cookie for the open state and the width                   |
| `@name`               | `string`                  |                      | Its name, for `InspectorHarness`                              |
| `@toolbar`            | `"auto" \| "on" \| "off"` | `off`                | When it renders the rail at the right (see Toolbar)           |

It yields `Content`, `Pane`, `Trigger`, `open`, `setOpen`, `toggle`, `layout` (`compact`, `medium`
or `expanded`), `isCompact`, `Toolbar` (its block goes at the top of the shell rail) and
`hasToolbar` (whether the app has a rail).

| Part      | Argument    | Type            | Default               | What it does                                    |
| --------- | ----------- | --------------- | --------------------- | ----------------------------------------------- |
| `Pane`    | `@label`    | `string`        | `Inspector`           | Its name, and the name of the sheet             |
| `Pane`    | `@material` | `boolean`       | `false`               | Whether the `<aside>` is a material (`sidebar`) |
| `Trigger` | `@label`    | `string`        | `Toggle Inspector`    | Its name for assistive technology               |
| `Trigger` | `@icon`     | a `lucide` icon | lucide's `PanelRight` | Its icon                                        |

`Pane` yields `Header`, `Title` (an `<h2>`) and `Body`, each optional.

### Data attributes

| Part      | Attribute                     | Value                                         |
| --------- | ----------------------------- | --------------------------------------------- |
| root      | `data-jn-inspector`           | present                                       |
| root      | `data-state`                  | `open` or `closed`                            |
| root      | `data-layout`                 | `compact`, `medium` or `expanded`             |
| root      | `data-compact`                | present while it is compact                   |
| root      | `data-test-jn`                | `inspector`                                   |
| content   | `data-jn-inspector-content`   | present                                       |
| pane      | `data-jn-inspector-pane`      | `inline` on the `<aside>`, `sheet` in a sheet |
| separator | `data-jn-inspector-separator` | present                                       |
| trigger   | `data-jn-inspector-trigger`   | present                                       |
| header    | `data-jn-inspector-header`    | present                                       |
| title     | `data-jn-inspector-title`     | present                                       |
| body      | `data-jn-inspector-body`      | present                                       |

### CSS variables

| Variable            | Default | What it sets          |
| ------------------- | ------- | --------------------- |
| `--inspector-width` | `18rem` | The width of the pane |

## Keyboard interactions

| Key                       | What it does                                               |
| ------------------------- | ---------------------------------------------------------- |
| `ArrowLeft`, `ArrowRight` | On the separator: makes the pane wider or narrower by 16px |
| `Home`, `End`             | On the separator: the pane's smallest or largest width     |
| `Ctrl+Alt` and the key    | Toggles the pane, with `@keyboardShortcut`                 |
| `Escape`                  | Closes the sheet of a compact or medium inspector          |

Right to left, the left and right arrows swap.

## Accessibility

- The pane is an `<aside>` with a name (`@label`). In a compact or medium inspector it is a modal
  dialog with the same name.
- The trigger has `aria-expanded`, and `aria-controls` in the expanded layout or
  `aria-haspopup="dialog"` while the pane is a sheet.
- The separator has `role="separator"`, a name, `aria-controls` and its value in pixels.
- When the pane closes with focus in it, focus moves to the trigger.

## Testing

`InspectorHarness` from `@ember-joinery/test-support` drives an inspector:

```ts
import { InspectorHarness } from '@ember-joinery/test-support'

const inspector = new InspectorHarness('document') // <Inspector @name="document">
await inspector.close()
await inspector.read('isOpen').should.be.false()
```

| Member                | What it is                                                   |
| --------------------- | ------------------------------------------------------------ |
| `isOpen`              | Whether the pane (or the sheet) is open                      |
| `layout`              | `compact`, `medium` or `expanded`                            |
| `isCompact`           | Whether it is compact                                        |
| `hasShellToolbar`     | Whether it renders the rail                                  |
| `shellToolbar`        | The rail, a `ShellToolbarHarness`; throws when there is none |
| `isSheet`             | Whether the pane is a sheet: compact or medium               |
| `content`             | The content's element                                        |
| `pane`                | The `<aside>`, or the sheet's content; `null` while closed   |
| `label`               | The pane's name                                              |
| `title`               | The text of the pane's `Title`                               |
| `trigger`             | The trigger, or `null`                                       |
| `sheet`               | The `SheetHarness` of the sheet                              |
| `separator`           | The resize handle, or `null`                                 |
| `width`               | The open pane's width in CSS pixels                          |
| `toggle()`            | Clicks the trigger                                           |
| `open()`, `close()`   | Opens or closes the pane, if it is not so already            |
| `pressSeparator(key)` | Focuses the resize handle and presses a key on it            |
