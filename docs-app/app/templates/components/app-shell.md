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

The controls of the rail (`RailButton`, `RailGroup`, `RailTabs`, `RailAction`) are a second item:

```bash
npx ember-joinery add app-shell shell-rail
```

The drill-down stack (`ShellStack`, `ShellPage`) is a third item:

```bash
npx ember-joinery add app-shell shell-rail shell-stack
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
  (`--jn-shell-scroll-fade`), where the content scrolls in its own box. The fades are two
  gradients over the edges of the content, not a mask, so a scroll paints nothing again. A bar
  that stays at the top of the content is over the fade when it has `z-index: 2` or more. On a
  touch device, the scroll bar of the content does not show.
- **`ShellReadout`.** A debug line for a real device. In the content of the shell, it shows the
  posture, the surface on top, the widths of the window, and what each rail set holds. It reads
  them again each 500 ms. See [Device Shell](/shells/web-device-shell.md#what-the-rail-holds-on-the-device).
- **The mark of the tabs.** In the rail and on the content, `RailTabs` has one mark: a circle
  with the same space to the pill on each side. It moves to the chosen tab on the spring.
- **A locked tab.** A tab with `@locked={{true}}` is dim and has `aria-disabled`. A press on it
  does not change the value. The tabs call `@onLocked` with its value, so the app can tell the
  user why. The arrow keys still move focus to it.
- **The floating controls are over the page.** With no strip, the controls have `z-index: 9`,
  under the surfaces (10). A bar of the page that stays at the top must have `z-index: 8` or
  less, else it takes the touch of the menu button.

A modal with the steps of a flow gives its own rail set. The main action stays under the Back
button, and the content of the shell fades at its edges:

```gts
<AppShell @scrollFade={{true}} as |shell|>
  <shell.Main>
    {{outlet}}
    <shell.Modal @label="Camera" @open={{this.open}} @onOpenChange={{this.setOpen}} as |surface|>
      <ShellModalItems>
        <RailButton @icon={{ArrowLeft}} @label="Back" {{on "click" surface.close}} />
        <RailAction @icon={{Camera}} @label="Shutter" @push={{false}} {{on "click" this.shoot}} />
      </ShellModalItems>
      <Viewfinder />
    </shell.Modal>
  </shell.Main>
</AppShell>
```

## Groups, a split and a locked tab

`ShellList` is a list in groups. The header of each group stays at the top of the page while its
group is there. The list is as wide as the page and no more: a long name is cut with an ellipsis
(`group.Text`), and the header is not under the rail. With floating controls, the top padding of
the header has the safe area, and its title starts after the floating menu button.

`ShellSplit` shows a list and a detail side by side on the open iPhone Duo in landscape, where
the page is 867 px wide. Each side scrolls in its own box, and a header sticks in its own side.
In each other posture it is not split: render one page. Its block has `isSplit`, and so have
`AppShell` and `<UseShell>`.

<Example @name="app-shell-list" @title="Groups, a split and a locked tab" @block={{true}} />

- A `ShellPage` in a side does not move in or out. The list stays in view, so no page covers it.
- While the two sides show, the rail has no Back control, and the menu button stays.
- Open in landscape, a [Sidebar](/components/sidebar.md) is a column of the page, under the
  floating menu button. While the sidebar is open, that button does not show. This applies only
  when the sidebar has a trigger of its own (`<sidebar.Trigger>` in its header), so the user can
  close it.

## Motion

The shell animates only `transform`, `opacity` and `clip-path`. No layout runs while it moves.

- When the rail set changes, each control moves from its own centre. A button, a group and the
  tabs scale from 0.86 and fade. The main action only fades. A control that the two sets have
  in the same place does not move. The old set goes in 180 ms. The new set comes in 260 ms, and
  starts 60 ms after the tap. See the CSS variables for the numbers.
- With `prefers-reduced-motion`, a rail set is a plain fade of 120 ms. `@motion="reduced"` gives
  that fade always. With `@motion="none"`, a rail set changes in one frame and a press has no
  spring. The surfaces then have the plain fade.

- A surface has its final box from the start. It grows from the circle of the control that
  opened it, with `clip-path`, and goes back into that circle.
- `@forceMount` on a surface keeps it rendered while it is closed, hidden and inert. The tap
  that opens it then changes only attributes, so its motion starts in the frame of the tap. It
  is `false` by default. Give `true` where the content is cheap, such as the navigation of a
  menu. Keep `false` where the content must not exist while closed, such as a camera that
  starts when it renders.
- The mirror of the rail (`@railBackdrop="mirror"`) makes its copy of the content only when the
  shell is at rest, and not for a change that only follows focus, hover or a press. The mirror
  of a video draws 30 frames each second at most, and none while the video does not show.

```gts
<shell.Modal @label="Filters" @forceMount={{true}} @open={{this.open}} @onOpenChange={{this.setOpen}}>
  <Filters />
</shell.Modal>
```

### The press, and a surface that waits for data

Each control of the shell and of [Camera Capture](/components/camera-capture.md) has one press
motion. It goes down under the finger (`--jn-press-scale`, `--jn-press-time`) and springs back.
A fast tap shows the whole press. A control whose rail set goes with the same tap shows until
its press is done.

A surface grows from the control of the last press. Open the surface in the task of the press,
with a placeholder, and fill it when the data is there. Do not wait for a call of the server
before you set `@open`:

```gts
openCamera = async () => {
  this.open = true // the surface grows from the button now
  this.draft = await this.store.createDraft() // its content comes later
}
```

```gts
<shell.Modal @label="Camera" @open={{this.open}} @onOpenChange={{this.setOpen}}>
  {{#if this.draft}}<Capture @draft={{this.draft}} />{{else}}<Skeleton class="h-48" />{{/if}}
</shell.Modal>
```

When the app cannot do that (the surface is in a route that renders after the call), the shell
keeps the circle and the colour of the pressed control for 3 seconds, also when that control is
not in the page any more. A surface that opens in that time grows from it.

### Close, then change the route

A route can own a surface: the modal of a capture route, with its `ShellModalItems`. When the
app leaves that route, the router removes the surface and its controls in one frame, with no
motion. Close the surface first, and then change the route. The `close` of the block of a
surface gives a promise. It resolves when the exit motion of the surface and of its rail set is
done:

```gts
leave = async (close: () => Promise<void>) => {
  await close() // the surface and its rail set go out
  this.router.transitionTo('posts')
}
```

```gts
<shell.Modal @label="Capture" @open={{this.open}} @onOpenChange={{this.setOpen}} as |modal|>
  <ShellModalItems>
    <RailButton @icon={{ArrowLeft}} @label="Back" {{on "click" (fn this.leave modal.close)}} />
  </ShellModalItems>
</shell.Modal>
```

Do not change the route in `@onOpenChange`: it runs at the start of the exit motion. A service
that closes the surface with its own state can wait with `shell.atRest()` of `<UseShell>`. The
wait is 1 second at most.

## The drill-down stack

`ShellStack` is the stack of pages of one section: a list, and the pages that a row pushes over
it. Render one `ShellPage` for each page that is open, the root first. The app owns which pages
are open.

```gts
<shell.Main>
  <ShellStack>
    <ShellPage @title="Posts">
      {{#each this.posts as |post|}}
        <button type="button" {{on "click" (fn this.open post)}}>{{post.title}}</button>
      {{/each}}
    </ShellPage>
    {{#if this.post}}
      <ShellPage @title={{this.post.title}} @onBack={{this.close}}>…</ShellPage>
    {{/if}}
  </ShellStack>
</shell.Main>
```

- **Push.** A page that comes over the others moves in from the right, on the spring with no
  bounce. Focus goes to its heading.
- **Pop.** A page that goes moves out to the right, on the calm curve. Focus goes back to the
  row that opened it. Escape does not go back.
- **The page under the top one** keeps its scroll position. It is hidden and inert while it is
  covered.
- **Back.** While the stack that shows has depth, the rail starts with a Back control in the
  place of the menu button. The floating controls do the same. Open in landscape, the menu
  button floats on the page, so Back is the first control of the rail. On a desktop, Back is in
  the page. Each page over the root shows the title of the page before over its own title: that
  is a Back control too. Each Back control is a button named `Back to` and that title.
- **Sections.** Give each section its own `ShellStack`, and `@active={{false}}` to those that do
  not show. They stay rendered, so each section keeps its stack and each page its scroll
  position. A press on the tab of `RailTabs` that is already chosen goes to the root.

Each page scrolls in its own box. Use the stack in a shell whose content does not scroll with
the document: `@fullscreen`, or the rail in the strip.

`ShellStack` is not [Navigation Stack](/components/navigation-stack.md). That one shows one
screen at a time, and moves it in a view transition of the router. `ShellStack` keeps each page
rendered, so a covered page keeps its scroll position, and the shell gives the Back control.

### With the router

The nested routes are the pages. The route of the section renders the stack, its root page and
an `{{outlet}}`. Each route below it renders one `ShellPage` and an `{{outlet}}` for the page
over it. `@onBack` goes to the route before, and `@onRoot` to the root route.

```gts
// app/templates/posts.gts
<ShellStack @onRoot={{this.toPosts}}>
  <ShellPage @title="Posts">
    {{#each @model as |post|}}
      <LinkTo @route="posts.post" @model={{post.id}}>{{post.title}}</LinkTo>
    {{/each}}
  </ShellPage>
  {{outlet}}
</ShellStack>
```

```gts
// app/templates/posts/post.gts
<ShellPage @title={{@model.title}} @onBack={{this.toPosts}}>
  {{#if this.post.isPending}}<Skeleton class="h-48" />{{else}}<Post @post={{this.post.value}} />{{/if}}
</ShellPage>
{{outlet}}
```

A pushed page must not wait for its data. The router renders a route only when its `model` hook
is done, so do not return the promise of the data from the hook. There are two ways:

- Return an object that holds the promise, and show a placeholder in the page until the promise
  is done. The page is there in the frame of the tap.
- Give the route a `loading` template that renders a `ShellPage` with the same title. The page
  of the route takes its place when the data is there. A page that takes the place of another
  does not move again.

To keep the stack of each section across the tabs, keep the last address of each section, and
make the transition to it when the user chooses its tab.

A component that is not in the block of the shell reads the shell with `UseShell`:

```gts
<UseShell as |shell|>
  {{#if (eq shell.chrome "bar")}}<Heading>Posts</Heading>{{/if}}
</UseShell>
```

## Safe areas

The bars stay out of the device's safe areas: the notch and the home indicator. They use the
`--jn-safe-top`, `--jn-safe-right`, `--jn-safe-bottom` and `--jn-safe-left` tokens for this. The
tokens are 0 in a browser tab. For an installed app on a phone, add `viewport-fit=cover` to the
page's viewport meta tag.

## RTL

Inside an element with `dir="rtl"`, the shell lays out from right to left (see
[Direction](/primitives/direction.md)). The sidebar is on the right, and the aside is on the left.

## API Reference

| Argument              | Type                            | Default                | What it does                                              |
| --------------------- | ------------------------------- | ---------------------- | --------------------------------------------------------- |
| `@layout`             | `"default" \| "alt"`            | `default`              | `alt` runs the sidebar and the aside the full height      |
| `@fullscreen`         | `boolean`                       | `false`                | The shell fills the window, and only the content scrolls  |
| `@skipLink`           | `boolean`                       | `true`                 | Whether it starts with a link that skips to the content   |
| `@skipLinkLabel`      | `string`                        | `Skip to main content` | The skip link's text                                      |
| `@name`               | `string`                        |                        | Its name, for `AppShellHarness` (`data-test-jn-name`)     |
| `@toolbar`            | `"auto" \| "on" \| "off"`       | `auto`                 | When it renders the rail at the right (see Toolbar)       |
| `@scrollFade`         | `boolean`                       | `false`                | The content fades at the top and bottom of its scroll box |
| `@ready`              | `boolean`                       | `true`                 | `false` keeps `shell.Splash` on the screen                |
| `@railBackdrop`       | `"none" \| "mirror"`            | `none`                 | What the rail in the strip draws under its buttons        |
| `@railBackdropSource` | `Element \| string`             |                        | What the mirror shows, in place of the whole content      |
| `@motion`             | `"auto" \| "reduced" \| "none"` | `auto`                 | How much the shell moves (see Motion)                     |

It yields its regions, `mainId` (the id of `Main`) and `hasToolbar` (whether the app has a rail).
It also yields `machine`, `posture`, `chrome` (`rail`, `floating`, `docked` or `bar`),
`isSplit` (whether the page has room for a `ShellSplit`), `captureStarted`, `captureStopped` and
`railOffset`.

`railOffset` is the safe offset of the rail in the strip: `{ top, bottom }`, in CSS pixels. `top`
is where the first control starts, with the room for the larger island while the app captures.
`bottom` is where the last control ends. Each is 0 with no strip. Put your own controls of the
strip between the two. The shell has the same values in CSS as `--jn-rail-top` and
`--jn-rail-bottom`.
The block of a surface has `close`, which gives a promise for the end of its exit motion. The surfaces are `Sheet`, `TakeOver`, `Modal`, `Menu` and
`Splash`. Each surface takes `@name`, `@label`, `@open`, `@onOpenChange` and `@forceMount`
(whether it stays rendered while closed, default `false`).

| Component           | What it is                                                                                       |
| ------------------- | ------------------------------------------------------------------------------------------------ |
| `RailButton`        | One control of the rail. `@label`, `@icon`, `@push` (starts the bottom part)                     |
| `RailAction`        | The main action. `@push={{false}}` keeps it in its place in the order                            |
| `RailGroup`         | One pill of commands. It yields `Button` and `Menu` (its context menu)                           |
| `RailTabs`          | The tabs of the rail. `@value`, `@onValueChange`, `@onLocked`. It yields `Tab` (`@locked`)       |
| `ShellToolbarItems` | Puts the controls of a page in the rail, or in place when there is no rail                       |
| `ShellMenuItems`    | Gives the rail set of the menu its controls                                                      |
| `ShellModalItems`   | Gives the rail set of a modal its controls, from in the modal                                    |
| `UseShell`          | Yields the shell of the device to a component that is not in the block of `AppShell`             |
| `ShellStack`        | The stack of pages of a section. `@active`, `@onRoot`, `@name`. It yields `depth`                |
| `ShellPage`         | A page of a stack. `@title`, `@onBack`, `@name`                                                  |
| `ShellList`         | A list in groups. `@name`. It yields `Group` (`@title`, `@count`), which yields `Row` and `Text` |
| `ShellSplit`        | A list and a detail side by side. `@name`. It yields `isSplit`, `List` and `Detail` (`@label`)   |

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

| Part      | Attribute                                                                           | Value                                           |
| --------- | ----------------------------------------------------------------------------------- | ----------------------------------------------- |
| root      | `data-jn-app-shell`                                                                 |                                                 |
| root      | `data-layout`                                                                       | its `@layout`                                   |
| root      | `data-fullscreen`                                                                   | present while `@fullscreen`                     |
| root      | `data-test-jn`                                                                      | `app-shell`                                     |
| skip link | `data-jn-app-shell-skip-link`                                                       |                                                 |
| header    | `data-jn-app-shell-header`                                                          |                                                 |
| sidebar   | `data-jn-app-shell-sidebar`                                                         |                                                 |
| main      | `data-jn-app-shell-main`                                                            |                                                 |
| aside     | `data-jn-app-shell-aside`                                                           |                                                 |
| footer    | `data-jn-app-shell-footer`                                                          |                                                 |
| a bar     | `data-scroll-edge`                                                                  | `hard` or `soft`; absent for `none`             |
| a surface | `data-idle`                                                                         | present while it is closed at rest              |
| a stack   | `data-jn-shell-stack`                                                               |                                                 |
| a stack   | `data-active`                                                                       | present while it shows                          |
| a stack   | `data-depth`                                                                        | the pages over the root                         |
| a page    | `data-jn-shell-page`                                                                |                                                 |
| a page    | `data-motion`                                                                       | `push` on a page that was pushed                |
| root      | `data-motion`                                                                       | `reduced` or `none`; absent for the full motion |
| a tab     | `data-locked`                                                                       | present on a locked tab                         |
| a list    | `data-jn-shell-list`                                                                |                                                 |
| a list    | `data-jn-shell-list-group`, `-header`, `-title`, `-count`, `-rows`, `-row`, `-text` | the parts of a list                             |
| a split   | `data-jn-shell-split`                                                               |                                                 |
| a split   | `data-split`                                                                        | present while its two sides show                |
| a side    | `data-jn-shell-split-pane`                                                          | `list` or `detail`                              |

### CSS variables

| Variable                       | Default  | What it sets                                                 |
| ------------------------------ | -------- | ------------------------------------------------------------ |
| `--app-shell-header-height`    | `3.5rem` | The header's height, without the top safe area               |
| `--app-shell-footer-height`    | `3.5rem` | The footer's height, without the bottom safe area            |
| `--jn-app-shell-top`           | computed | The room the header takes, safe area included; 0 without one |
| `--jn-app-shell-bottom`        | computed | The room the footer takes, safe area included; 0 without one |
| `--jn-shell-scroll-fade`       | `2.5rem` | The height of each fade of `@scrollFade`                     |
| `--jn-press-scale`             | `0.9`    | How small a control gets under the finger                    |
| `--jn-press-time`              | `0.12s`  | How long a control takes to go down                          |
| `--jn-rail-set-out`            | `0.18s`  | How long a control of a rail set takes to go                 |
| `--jn-rail-set-in`             | `0.26s`  | How long a control of a rail set takes to come               |
| `--jn-rail-set-wait`           | `0.06s`  | How long the new rail set waits after the tap                |
| `--jn-rail-set-scale`          | `0.86`   | The scale that a button, a group and the tabs start from     |
| `--jn-rail-set-reduced`        | `0.12s`  | The fade of a rail set with reduced motion                   |
| `--jn-rail-tab-locked-opacity` | `0.32`   | The opacity of a locked tab                                  |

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
- A `ShellPage` is a `<section>` with its title as its name. It is the region that scrolls, so
  it has `tabindex="0"` too. Its heading gets focus when the page is pushed. Each Back control
  is a `<button>` named `Back to` and the title of the page before.

## Testing

`AppShellHarness` from `@ember-joinery/test-support` drives a shell:

```ts
import { AppShellHarness } from '@ember-joinery/test-support'

const shell = new AppShellHarness()
await shell.read('layout').should.equal('default')
await shell.skipToMain()
await shell.read('mainHasFocus').should.be.true()
```

| Member               | What it is                                                                                  |
| -------------------- | ------------------------------------------------------------------------------------------- |
| `layout`             | Its `@layout`                                                                               |
| `isFullscreen`       | Whether it fills the window                                                                 |
| `header`             | The header's element                                                                        |
| `sidebar`            | The sidebar region's element                                                                |
| `main`               | The content's element                                                                       |
| `aside`              | The aside's element                                                                         |
| `footer`             | The footer's element                                                                        |
| `has(region)`        | Whether it has that region                                                                  |
| `skipLink`           | The skip link's element                                                                     |
| `skipLinkLabel`      | The skip link's text, or `''`                                                               |
| `mainHasFocus`       | Whether focus is on the content                                                             |
| `hasShellToolbar`    | Whether it renders the rail                                                                 |
| `shellToolbar`       | The rail, a `ShellToolbarHarness` (`label`, `controls`, `items`); throws when there is none |
| `chrome`             | Where its controls go: `rail`, `floating`, `docked` or `bar`                                |
| `posture`            | The posture of the device                                                                   |
| `stripSide`          | The side of the system strip: `right`, `left` or `none`                                     |
| `railBackdrop`       | What the rail draws under its buttons: `none` or `mirror`                                   |
| `mirror`             | The mirror of the rail, or `null`                                                           |
| `reducedMotion`      | Whether it uses plain fades and no springs                                                  |
| `motion`             | How much it moves: `full`, `reduced` or `none`                                              |
| `scrollFade`         | The height of the fade at the `top` and at the `bottom` of the content, in pixels           |
| `animatedProperties` | The CSS properties that animate now in the shell: none of the layout                        |
| `skipToMain()`       | Follows the skip link                                                                       |

To test the rail, `setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)` puts each test of
the module on the closed iPhone Duo, so `@toolbar="auto"` renders the rail. Its `set(undefined)`
gives the real window back. `setupSystemRail` is deprecated.

```ts
import { POSTURE_INPUTS, setupDevicePosture } from '@ember-joinery/test-support'

const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)
await render(<template><Posts /></template>)
await shell.read('hasShellToolbar').should.be.true()
await shell.shellToolbar.read('itemNames').should.eql(['New post'])
```

The controls and the surfaces have their own harnesses:

| Harness               | Members                                                                                                                                                                                                                           |
| --------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `ShellToolbarHarness` | `controlNames`, `itemNames`, `railSet`, `setControls(set)`, `setControlNames(set)`, `kept`, `keptNames`, `press(name)`, `tap(control)`, `stripFaults`, `floatingFaults`, `moved()`, `backControl`, `back()`, `animatedProperties` |
| `RailButtonHarness`   | `label`, `isKept`, `press()`                                                                                                                                                                                                      |
| `RailActionHarness`   | The members of `RailButtonHarness`                                                                                                                                                                                                |
| `RailGroupHarness`    | `label`, `commands`, `command(name)`, `run(name)`, `toggleMenu()`, `isMenuOpen`, `menu`, `menuItems`, `pick(name)`                                                                                                                |
| `RailTabsHarness`     | `tabs`, `selected`, `locked`, `select(name)`, `pill`, `mark`, `moved()`, `animatedProperties`                                                                                                                                     |
| `ShellSurfaceHarness` | `kind`, `isOpen`, `label`, `inner`, `hasFocus`, `buttons`, `press(name)`, `grown()`, `railBackdrop`, `origin`, `animatedProperties`                                                                                               |
| `ShellStackHarness`   | `depth`, `isActive`, `pages`, `titles`, `top`, `leaving`, `back()`, `moved()`                                                                                                                                                     |
| `ShellPageHarness`    | `title`, `heading`, `backControl`, `backLabel`, `previousTitle`, `isCovered`, `isVisible`, `scrollTop`, `scrollTo(top)`, `hasHeadingFocus`, `back()`, `moved()`                                                                   |
| `ShellListHarness`    | `groups`, `headers`, `titles`, `rows`, `rowNames`, `texts`, `cutRows`                                                                                                                                                             |
| `ShellSplitHarness`   | `isSplit`, `list`, `detail`                                                                                                                                                                                                       |
| `ShellSplashHarness`  | `exists`                                                                                                                                                                                                                          |
| `ShellReadoutHarness` | `line`                                                                                                                                                                                                                            |

The shell wraps the app, so the parts inside it belong to the components around them. To make a
page object, extend the harness. Declare the app's components in it with `@child`.
