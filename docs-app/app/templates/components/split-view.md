# Split View

Two or three columns side by side: a sidebar, an optional content list, and a detail. A narrow
view shows one column at a time. Two breakpoints give three layouts.

shadcn/ui has no Split View. This is Joinery's own, modelled on SwiftUI's `NavigationSplitView` and
UIKit's `UISplitViewController`. For the narrow layout, it follows Saas UI's `SplitPage`. It uses
the [Resizable](/primitives/resizable.md) primitive. So each line between two columns is a separator
that a pointer or the keyboard moves.

<Example @name="split-view-demo" @title="Split View" />

## Installation

```bash
pnpm add @ember-joinery/ember lucide
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add split-view
```

It also copies the components that it uses: Button and Icon.

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { SplitView } from '@ember-joinery/ember'
```

## Usage

```gts
<SplitView as |view|>
  <view.Sidebar>…</view.Sidebar>
  <view.Detail>
    <view.SidebarToggle />
    …
  </view.Detail>
</SplitView>
```

The view fills its parent (`width: 100%`, `height: 100%`), so give the parent or the view a
height. Each column is a `<section>` with a name (`@label`), and its content scrolls when it
does not fit. `Sidebar` and `Content` take `@minWidth`, `@defaultWidth` and `@maxWidth` in
pixels. They keep their width when the view changes size. `Detail` takes the rest.
`@resizable={{false}}` gives fixed widths with a 1px line between the columns.

## Three columns

Add `Content` between the sidebar and the detail for a list, as in a mail app. `@material` makes
a column a material (the `sidebar` surface of `materials.css`).

<Example @name="split-view-three-column" @title="Three columns" @block={{true}} />

## Visibility

`@visibility` says which columns a wide view shows, as SwiftUI's
`NavigationSplitViewVisibility`: `all`, `double-column` (no sidebar) or `detail-only`. Control it
with `@visibility` and `@onVisibilityChange`, or give `@defaultVisibility` and let the view keep
it. `SidebarToggle` is a button that hides and shows the sidebar. In three columns, it switches
between `all` and `double-column`. In two columns, it switches between `all` and `detail-only`. The
view also yields `visibility`, `setVisibility` and `toggleSidebar`.

## Modes

`@mode` says how the sidebar comes back when the view is too narrow for its columns side by side.
Too narrow means narrower than the default widths of the leading columns plus the detail's
`@minWidth` (320).

- `tile` (the default): the columns share the width.
- `overlay`: the sidebar slides over the detail, with a backdrop behind it. Focus moves into the
  sidebar. Escape or a click on the backdrop closes it, and focus goes back.
- `displace`: the sidebar pushes the detail, which keeps its width and goes partly off the
  trailing edge.

The view does not hide the sidebar on its own when the view becomes too narrow. Start with
`@defaultVisibility="detail-only"`, or control `@visibility`.

<Example @name="split-view-modes" @title="Modes" />

## Compact

A view narrower than `@compactBreakpoint` (768 pixels) shows one column at a time, as a stack. The
view measures its own width for this, not the window's. `@compactColumn`, `@defaultCompactColumn`
and `@onCompactColumnChange` say which column. The default is `sidebar`.

When the user picks an item, call `view.showColumn`. Put a `BackButton` in the column that shows the
item. `BackButton` renders only in a narrow view that is past its first column. `SidebarToggle`
renders only in a wide view, or with `@compactMode="overlay"`. So one template is correct for the
two layouts.

<Example @name="split-view-compact" @title="Compact" />

## Breakpoints

A view has a layout from two breakpoints, as Material's window size classes:

- `compact`: narrower than `@compactBreakpoint`. The view shows one column at a time.
- `medium`: from `@compactBreakpoint` to `@expandedBreakpoint`. The view is too narrow for its
  columns side by side, so the sidebar shows as `@mode` says. With `tile`, the columns share the
  width.
- `expanded`: from `@expandedBreakpoint`.

By default, `@expandedBreakpoint` is `@compactBreakpoint`, so a view has no medium layout. The
view yields its `layout`. It calls `@onLayoutChange` with its first layout, then with each new
layout. Use the layout to change a column, or its `@defaultWidth`. Each new layout starts the
columns at their default widths. A new layout keeps the detail in the page, so the detail keeps its
scroll position and its focus.

`@compactMode="overlay"` keeps the sidebar out of the stack of a compact view. Then the compact view
shows the detail, or `@defaultCompactColumn`. `SidebarToggle` shows the sidebar over it, as
`@mode="overlay"` does. Use it for a sidebar that is a menu. `view.showColumn` closes the sidebar.

In the example, the frame's 375, 768 and 1440 pixel viewports show the three layouts.

<Example @name="split-view-breakpoints" @title="Breakpoints" />

shadcn/ui has one breakpoint: its Sidebar is a sheet below 768 pixels (`useIsMobile`). It has no
second breakpoint, and no compact mode. ember-primitives has no breakpoints. So the breakpoints use
the arguments of the Compact section.

## Persistence

The view keeps its visibility and the widths of its columns in a cookie. It updates the cookie each
time the user changes one of these. `@cookieName` sets the cookie's name (default
`split_view_state`; `false` for no cookie). Read the cookie with `splitViewStateFromCookie()`. Give
its values back to the view:

```gts
import { SplitView, splitViewStateFromCookie } from '@ember-joinery/ember'

const saved = splitViewStateFromCookie()

<template>
  <SplitView @defaultVisibility={{saved.visibility}} as |view|>
    <view.Sidebar @defaultWidth={{saved.sidebar}}>…</view.Sidebar>
    <view.Content @defaultWidth={{saved.content}}>…</view.Content>
    <view.Detail>…</view.Detail>
  </SplitView>
</template>
```

## Toolbar

On the iPhone Duo outer screen, a split view can render the shell rail at the right, as
[AppShell](/components/app-shell.md#toolbar) does. `@toolbar` is `off` by default, because the view does not know if it fills the screen. Set `@toolbar="auto"` when the view is the app's frame. Put the app's controls in
`Toolbar` and hide them in their usual place with `hasToolbar`. A page's
`<ShellToolbarItems>` go into the rail.

## RTL

Inside an element with `dir="rtl"` (see [Direction](/primitives/direction.md)), the sidebar is on
the right. The arrow keys on a separator swap. The icons of the toggle and the back button flip.

## API Reference

| Argument                 | Type                                        | Default                                | What it does                                        |
| ------------------------ | ------------------------------------------- | -------------------------------------- | --------------------------------------------------- |
| `@visibility`            | `"all" \| "double-column" \| "detail-only"` |                                        | The columns a wide view shows, controlled           |
| `@defaultVisibility`     | the same                                    | `all`                                  | The first visibility, uncontrolled                  |
| `@onVisibilityChange`    | `(visibility) => void`                      |                                        | Called with each new visibility                     |
| `@mode`                  | `"tile" \| "overlay" \| "displace"`         | `tile`                                 | How the sidebar shows in a view too narrow for it   |
| `@resizable`             | `boolean`                                   | `true`                                 | Whether the separators move                         |
| `@compactBreakpoint`     | `number`                                    | `768`                                  | The width in pixels below which it is compact       |
| `@expandedBreakpoint`    | `number`                                    | `@compactBreakpoint`                   | The width in pixels from which it is expanded       |
| `@onLayoutChange`        | `(layout) => void`                          |                                        | Called with the first and each new layout           |
| `@compactMode`           | `"stack" \| "overlay"`                      | `stack`                                | How a compact view shows the sidebar                |
| `@compactColumn`         | `"sidebar" \| "content" \| "detail"`        |                                        | The column a compact view shows, controlled         |
| `@defaultCompactColumn`  | the same                                    | `sidebar`, or `detail` with an overlay | The first compact column, uncontrolled              |
| `@onCompactColumnChange` | `(column) => void`                          |                                        | Called with each new compact column                 |
| `@cookieName`            | `string \| false`                           | `split_view_state`                     | The cookie for the visibility and the widths        |
| `@name`                  | `string`                                    |                                        | Its name, for `SplitViewHarness`                    |
| `@toolbar`               | `"auto" \| "on" \| "off"`                   | `off`                                  | When it renders the rail at the right (see Toolbar) |

It yields:

| Name            | What it is                                                               |
| --------------- | ------------------------------------------------------------------------ |
| `Sidebar`       | The first column                                                         |
| `Content`       | The optional middle column, for a list                                   |
| `Detail`        | The last column, for the main content                                    |
| `SidebarToggle` | A ghost icon Button that hides and shows the sidebar (`@label`, `@icon`) |
| `BackButton`    | A ghost icon Button that goes to the column before (`@label`, `@icon`)   |
| `visibility`    | The visibility now                                                       |
| `setVisibility` | `(visibility) => void`                                                   |
| `toggleSidebar` | Hides or shows the sidebar; in a compact stack, shows the sidebar column |
| `layout`        | `compact`, `medium` or `expanded`                                        |
| `isCompact`     | Whether the view is compact                                              |
| `compactColumn` | The column a compact view shows                                          |
| `showColumn`    | `(column) => void`: sets the compact column                              |
| `Toolbar`       | Its block goes at the top of the shell rail; nothing without a rail      |
| `hasToolbar`    | Whether the app has a rail                                               |
| `back`          | Goes to the column before the compact column                             |

### Columns

| Argument        | On                   | Type      | Default                        | What it does                                    |
| --------------- | -------------------- | --------- | ------------------------------ | ----------------------------------------------- |
| `@label`        | each column          | `string`  | `Sidebar`, `Content`, `Detail` | Its name for assistive technology               |
| `@material`     | each column          | `boolean` | `false`                        | Whether it is a material (`sidebar` surface)    |
| `@as`           | each column          | a tag     | `section`                      | The tag to render                               |
| `@defaultWidth` | `Sidebar`, `Content` | `number`  | `256`, `320`                   | Its first width in pixels                       |
| `@minWidth`     | `Sidebar`, `Content` | `number`  | `180`, `240`                   | Its smallest width in pixels                    |
| `@maxWidth`     | `Sidebar`, `Content` | `number`  | `400`, `480`                   | Its largest width in pixels                     |
| `@minWidth`     | `Detail`             | `number`  | `320`                          | The width it needs before `@mode` has an effect |

### Data attributes

| Part      | Attribute                      | Value                                                                 |
| --------- | ------------------------------ | --------------------------------------------------------------------- |
| root      | `data-jn-split-view`           | present                                                               |
| root      | `data-visibility`              | the visibility                                                        |
| root      | `data-mode`                    | its `@mode`                                                           |
| root      | `data-sidebar`                 | `tiled`, `overlaid`, `displaced` or `hidden`; none in a compact stack |
| root      | `data-layout`                  | `compact`, `medium` or `expanded`                                     |
| root      | `data-compact`                 | present while it is compact                                           |
| root      | `data-compact-mode`            | its `@compactMode`                                                    |
| root      | `data-compact-column`          | the compact column                                                    |
| root      | `data-test-jn`                 | `split-view`                                                          |
| group     | `data-jn-split-view-group`     | present on the element that holds the columns                         |
| column    | `data-jn-split-view-column`    | `sidebar`, `content` or `detail`                                      |
| column    | `data-floating`                | present on an overlaid sidebar                                        |
| separator | `data-jn-split-view-separator` | present                                                               |
| backdrop  | `data-jn-split-view-backdrop`  | present                                                               |
| toggle    | `data-jn-split-view-toggle`    | present                                                               |
| back      | `data-jn-split-view-back`      | present                                                               |

The Resizable primitive also sets `data-test-jn-part="panel"` on each column and
`data-test-jn-part="handle"` on each separator.

## Keyboard interactions

| Key                       | What it does                                                 |
| ------------------------- | ------------------------------------------------------------ |
| `Tab`                     | Moves focus to the next control or separator                 |
| `ArrowLeft`, `ArrowRight` | On a separator: makes the column before it narrower or wider |
| `Home`, `End`             | On a separator: the column's smallest or largest width       |
| `F6`                      | On a separator: moves focus to the next separator            |
| `Escape`                  | Closes an overlaid sidebar                                   |

Right to left, the left and right arrows swap.

## Accessibility

- Each column is a region with a name. Give `@label` a name that says what the column holds
  (`Mailboxes`, `Messages`).
- Each separator has `role="separator"`, a name (`Resize the sidebar`), `aria-controls` and its
  value, as the APG window splitter pattern.
- The toggle has `aria-expanded` and `aria-controls`. When the sidebar closes with focus in it,
  focus moves to the element that opened the sidebar. Or it moves to a toggle outside the sidebar.
- A narrow view hides the column that had focus when it shows a different column. Focus then
  moves to the column that shows (it has `tabindex="-1"`, and no focus ring).
- A compact view hides the columns it does not show from assistive technology.
- With `@compactMode="overlay"`, the toggle of a compact view has `aria-expanded`. Focus moves into
  the sidebar when it opens, and back to the toggle when it closes.
- The overlaid sidebar slides in only when the user did not ask for reduced motion.

## Testing

`SplitViewHarness` from `@ember-joinery/test-support` drives a split view:

```ts
import { SplitViewHarness } from '@ember-joinery/test-support'

const view = new SplitViewHarness('mail') // <SplitView @name="mail">
await view.toggleSidebar()
await view.read('visibility').should.equal('double-column')
await view.read('columnNames').should.eql(['content', 'detail'])
```

| Member                         | What it is                                                              |
| ------------------------------ | ----------------------------------------------------------------------- |
| `columns`, `columnNames`       | The columns it shows now, and their names                               |
| `has(column)`                  | Whether it shows the column                                             |
| `column(name)`                 | A shown column's element                                                |
| `sidebar`, `content`, `detail` | The same, by name                                                       |
| `widthOf(column)`              | A shown column's width in CSS pixels                                    |
| `visibility`                   | `all`, `double-column` or `detail-only`                                 |
| `mode`                         | Its `@mode`                                                             |
| `sidebarLayout`                | `tiled`, `overlaid`, `displaced` or `hidden`; `null` in a compact stack |
| `layout`                       | `compact`, `medium` or `expanded`                                       |
| `isCompact`                    | Whether it is compact                                                   |
| `hasShellToolbar`              | Whether it renders the rail                                             |
| `shellToolbar`                 | The rail, a `ShellToolbarHarness`; throws when there is none            |
| `compactMode`                  | Its `@compactMode`                                                      |
| `compactColumn`                | The compact column                                                      |
| `separators`                   | The separators between the shown columns                                |
| `backdrop`                     | The backdrop of an overlaid sidebar, or `null`                          |
| `sidebarToggle`, `backButton`  | The buttons, or `null`                                                  |
| `toggleSidebar()`              | Clicks the sidebar toggle                                               |
| `back()`                       | Clicks the back button                                                  |
| `showColumn(column)`           | Shows a compact column, as the app's `showColumn` does                  |
| `pressBackdrop()`              | Clicks the backdrop                                                     |
| `pressSeparator(index, key)`   | Focuses a separator and presses a key on it                             |
