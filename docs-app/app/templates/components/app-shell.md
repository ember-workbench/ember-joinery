# App Shell

The frame of an app: a header, a sidebar, the content, an aside and a footer, each a landmark.

shadcn/ui has no app shell. This is Joinery's own, after Saas UI's and Mantine's `AppShell`. It
is the base of the [Shells](/shells/index.md).

<Example @name="app-shell-demo" @title="App Shell" @block={{true}} />

## Installation

```bash
pnpm add @ember-joinery/ember
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add app-shell
```

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { AppShell } from '@ember-joinery/ember'
```

## Usage

```gts
<AppShell as |shell|>
  <shell.Header>Acme</shell.Header>
  <shell.Sidebar>…</shell.Sidebar>
  <shell.Main>{{outlet}}</shell.Main>
</AppShell>
```

Render only the regions the app has. The shell is a grid. The header and the footer go across,
and the sidebar, the content and the aside are between them. The page scrolls, and the bars
stick to the top and the bottom of the window.

The first element of the shell is a link, `Skip to main content`. It shows when it has focus,
and it moves focus to `Main`.

## Alt layout

`@layout="alt"` runs the sidebar and the aside the full height of the shell. The header and the
footer are then beside the sidebar, not over it.

<Example @name="app-shell-alt" @title="Alt layout" @block={{true}} />

## Fullscreen

`@fullscreen={{true}}` makes the shell the size of the window. Only the content scrolls, and it
scrolls under the bars, as in an installed app. Use it for a PWA or an Electron app. The bars
are [materials](/getting-started/materials.md): where the app asks for glass, they blur the
content behind them.

<Example @name="app-shell-fullscreen" @title="Fullscreen" @block={{true}} />

## With the Sidebar

Put Joinery's [Sidebar](/components/sidebar.md) in the sidebar region. The `SidebarProvider`
goes round the shell, so the header can hold the trigger. In the default layout, the fixed
sidebar starts below the header. In the alt layout, it runs the full height.

<Example @name="app-shell-sidebar" @title="With the Sidebar" @block={{true}} />

## Toolbar

The iPhone Duo outer screen has a system rail at the right, and Safari lets the page draw under
it, in portrait and in landscape. On that screen, the shell renders a rail of its own there:
`Toolbar`, an `<aside>` named `Toolbar`. On every other screen, nothing changes.

- Put the app's own controls, such as the sidebar trigger, in `<shell.Toolbar>`. Hide them in
  their usual place with `shell.hasToolbar`.
- Put a page's main actions in `<ShellToolbarItems>`, in any route. With a rail, they go into it,
  under the app's controls, each icon over its label. Without one, they render in place.

```gts
<AppShell as |shell|>
  <shell.Header>
    {{#unless shell.hasToolbar}}<s.Trigger />{{/unless}}
    Acme
  </shell.Header>
  <shell.Toolbar><s.Trigger /></shell.Toolbar>
  <shell.Main>{{outlet}}</shell.Main>
</AppShell>

{{! posts.gts }}
<ShellToolbarItems>
  <Button><Icon @icon={{Plus}} />New post</Button>
</ShellToolbarItems>
```

`@toolbar` sets when the rail shows: `auto` (the default) on a screen with a system rail, `on`
always, `off` never. The example forces it with `on`, and its switch sets `off`.

<Example @name="app-shell-toolbar" @title="Toolbar" @block={{true}} />

[WindowFrame](/components/window-frame.md) with `@fill`, [SplitView](/components/split-view.md)
and [Inspector](/components/inspector.md) have the same `Toolbar`. When shells are nested, the app still has one rail. The outermost
shell that asks for a rail renders it. The `Toolbar` blocks and the items of every shell inside
it go to that rail, and `hasToolbar` is the same in each. The rail's width is `--shell-toolbar-width`: the safe area at the right, at least 4.5rem. The
room at its top for the system controls is `--shell-toolbar-inset-top`: 13.5rem in portrait and
10.5rem in landscape.

The rail is at the physical right in a right-to-left page too, because the device's rail is
there. A shell without a rail keeps its grid as it is, and a server-side render has no rail.

Know these limits of the rail:

- A shell that asks for no rail cannot see the rail of a shell inside it. For example, an
  `Inspector` that is off holds a `WindowFrame` with `@fill`. Put the inspector's trigger in the
  window's `Toolbar`, not in the inspector's.
- `ShellToolbarItems` does not know when its region is hidden. Items in a hidden column of a
  compact `SplitView`, or in a region that CSS hides, still show in the rail. Keep those actions
  in place.
- Do not move one button out of a WAI-ARIA [Toolbar](/components/toolbar.md) into the rail. Its
  `item` modifier takes it out of the Tab order, and the arrow keys work only in the toolbar.
  Move the whole `Toolbar`, or render the button again without `item`.
- When the rail comes or goes, the `Toolbar` blocks and the items render again in their new
  place. State inside them, such as an open popover, does not stay.
- The `Toolbar` region renders nothing without a rail. A control that needs a modifier from a
  block, such as a Sheet's `trigger`, must be written twice: once in `Toolbar`, and once in its
  usual place under `{{#unless shell.hasToolbar}}`.

## The device shell

The outermost App Shell is also the shell of the device. In the installed app on the iPhone Duo,
its controls are a rail in the system strip. On a phone with no strip, the same controls float on
the content. On a desktop, they are standard controls in place.

The [Device Shell](/shells/web-device-shell.md) page shows the whole set: `RailButton`, `RailGroup`
with its context menu, `RailTabs`, `RailAction`, the four surfaces (`shell.Menu`, `shell.Sheet`,
`shell.TakeOver`, `shell.Modal`), and `ShellMenuItems` for the rail set of the menu.

- **The order of the rail.** The app's own controls are first, then the controls of the page in
  their order. A control with `@push` starts the bottom part. A `RailAction` is at the end by
  default; with `@push={{false}}` it stays in its place, such as directly under the menu button.
- **`ShellModalItems`.** The content of a modal gives the modal's rail set from in the modal, when
  it owns the state of those controls (the steps of a flow). It renders only with the rail in
  the strip.
- **`@scrollFade`.** The content fades at the top and the bottom of its scroll box
  (`--jn-shell-scroll-fade`), where the content scrolls in its own box.

## Safe areas

The bars stay out of the device's safe areas: the notch and the home indicator. They use the
`--jn-safe-top`, `--jn-safe-right`, `--jn-safe-bottom` and `--jn-safe-left` tokens for this. The
tokens are 0 in a browser tab. For an installed app on a phone, add `viewport-fit=cover` to the
page's viewport meta tag.

## RTL

Inside an element with `dir="rtl"`, the shell lays out from right to left (see
[Direction](/primitives/direction.md)). The sidebar is on the right, and the aside is on the left.

## API Reference

| Argument         | Type                      | Default                | What it does                                             |
| ---------------- | ------------------------- | ---------------------- | -------------------------------------------------------- |
| `@layout`        | `"default" \| "alt"`      | `default`              | `alt` runs the sidebar and the aside the full height     |
| `@fullscreen`    | `boolean`                 | `false`                | The shell fills the window, and only the content scrolls |
| `@skipLink`      | `boolean`                 | `true`                 | Whether it starts with a link that skips to the content  |
| `@skipLinkLabel` | `string`                  | `Skip to main content` | The skip link's text                                     |
| `@name`          | `string`                  |                        | Its name, for `AppShellHarness` (`data-test-jn-name`)    |
| `@toolbar`       | `"auto" \| "on" \| "off"` | `auto`                 | When it renders the rail at the right (see Toolbar)      |

It yields its regions, `mainId` (the id of `Main`) and `hasToolbar` (whether the app has a rail).

| Part      | Element    | Arguments                                                                     |
| --------- | ---------- | ----------------------------------------------------------------------------- |
| `Header`  | `<header>` | `@material` (default `true`), `@scrollEdge` (`hard`, `soft` or `none`), `@as` |
| `Sidebar` | `<nav>`    | `@label` (default `Main`), `@material` (default `false`), `@as`               |
| `Main`    | `<main>`   |                                                                               |
| `Aside`   | `<aside>`  | `@label` (default `Details`), `@material` (default `false`), `@as`            |
| `Footer`  | `<footer>` | `@material` (default `true`), `@scrollEdge` (`hard`, `soft` or `none`), `@as` |
| `Toolbar` | none       | Its block goes at the top of the rail. It renders nothing without a rail.     |

### Data attributes

The shell wraps the app, so its elements have no `data-slot`. Style them by these attributes.

| Part      | Attribute                     | Value                               |
| --------- | ----------------------------- | ----------------------------------- |
| root      | `data-jn-app-shell`           |                                     |
| root      | `data-layout`                 | its `@layout`                       |
| root      | `data-fullscreen`             | present while `@fullscreen`         |
| root      | `data-test-jn`                | `app-shell`                         |
| skip link | `data-jn-app-shell-skip-link` |                                     |
| header    | `data-jn-app-shell-header`    |                                     |
| sidebar   | `data-jn-app-shell-sidebar`   |                                     |
| main      | `data-jn-app-shell-main`      |                                     |
| aside     | `data-jn-app-shell-aside`     |                                     |
| footer    | `data-jn-app-shell-footer`    |                                     |
| a bar     | `data-scroll-edge`            | `hard` or `soft`; absent for `none` |

### CSS variables

| Variable                    | Default  | What it sets                                                 |
| --------------------------- | -------- | ------------------------------------------------------------ |
| `--app-shell-header-height` | `3.5rem` | The header's height, without the top safe area               |
| `--app-shell-footer-height` | `3.5rem` | The footer's height, without the bottom safe area            |
| `--jn-app-shell-top`        | computed | The room the header takes, safe area included; 0 without one |
| `--jn-app-shell-bottom`     | computed | The room the footer takes, safe area included; 0 without one |

## Keyboard interactions

| Key     | What it does                                                        |
| ------- | ------------------------------------------------------------------- |
| `Tab`   | From the top of the page, moves focus to the skip link and shows it |
| `Enter` | On the skip link, moves focus to the content                        |

## Accessibility

- Each region is a landmark: `<header>`, `<nav>`, `<main>`, `<aside>` and `<footer>`. The
  sidebar and the aside have names (`@label`). Thus two navigation landmarks on a page are
  different to assistive technology.
- A page has one `<main>`. Render `Main` one time.
- The skip link satisfies WCAG 2.4.1 (Bypass Blocks). Keep it, unless the app has its own.
- `Main` has `tabindex="-1"`, so the skip link can move focus to it. It shows no focus ring,
  because it is not a control.
- In fullscreen mode, `Main` is the region that scrolls. A region that scrolls must be in reach
  of the keyboard. Thus it has `tabindex="0"` and shows a focus ring. The arrow keys then scroll
  it.

## Testing

`AppShellHarness` from `@ember-joinery/test-support` drives a shell:

```ts
import { AppShellHarness } from '@ember-joinery/test-support'

const shell = new AppShellHarness()
await shell.read('layout').should.equal('default')
await shell.skipToMain()
await shell.read('mainHasFocus').should.be.true()
```

| Member            | What it is                                                                                  |
| ----------------- | ------------------------------------------------------------------------------------------- |
| `layout`          | Its `@layout`                                                                               |
| `isFullscreen`    | Whether it fills the window                                                                 |
| `header`          | The header's element                                                                        |
| `sidebar`         | The sidebar region's element                                                                |
| `main`            | The content's element                                                                       |
| `aside`           | The aside's element                                                                         |
| `footer`          | The footer's element                                                                        |
| `has(region)`     | Whether it has that region                                                                  |
| `skipLink`        | The skip link's element                                                                     |
| `skipLinkLabel`   | The skip link's text, or `''`                                                               |
| `mainHasFocus`    | Whether focus is on the content                                                             |
| `hasShellToolbar` | Whether it renders the rail                                                                 |
| `shellToolbar`    | The rail, a `ShellToolbarHarness` (`label`, `controls`, `items`); throws when there is none |
| `skipToMain()`    | Follows the skip link                                                                       |

To test the rail, `setupSystemRail(hooks)` emulates the iPhone Duo outer screen, so
`@toolbar="auto"` renders it. Its `set(false)` takes the rail away.

```ts
import { setupSystemRail } from '@ember-joinery/test-support'

const rail = setupSystemRail(hooks)
await render(<template><Posts /></template>)
await shell.read('hasShellToolbar').should.be.true()
```

The shell wraps the app, so the parts inside it belong to the components around them. To make a
page object, extend the harness. Declare the app's components in it with `@child`.
