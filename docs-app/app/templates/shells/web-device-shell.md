# Web device shell

An app frame that puts one set of controls where the device asks for them: in the system strip, on
the content, or in a bar.

<Example @name="web-device-shell" @title="web-device-shell" @block={{true}} @blockHeight={{800}} />

The shell is a fullscreen [App Shell](/components/app-shell.md). The page writes its controls one
time, in `ShellToolbarItems`. The shell reads the posture of the device and puts them in one of
three places:

- **A rail.** The installed app on the iPhone Duo has a system strip beside the page. The controls
  are a column of glass buttons in that strip.
- **Floating controls.** On a phone with no strip, the same controls float on the content. The menu
  button is at the top left, the commands are at the top right, and the tabs and the main action
  are at the bottom right.
- **A bar.** On a desktop, the controls are standard buttons with their names, in place.

The example frame is a browser tab, so it shows the bar or the floating controls. The rail shows in
the installed app on the device. To see the rail in a test, use `setupDevicePosture`.

## The order of the rail

The order of the controls in `ShellToolbarItems` is the order of the rail:

1. The menu button, from `shell.Toolbar`.
2. A `RailGroup` with the commands of the page, directly below the menu button. Do not set `@push`
   on it.
3. The `RailTabs`. They start the bottom part of the rail.
4. The `RailAction`, the main action. It is the last control.

## The surfaces

| Surface          | What it covers                   | What the rail shows                 |
| ---------------- | -------------------------------- | ----------------------------------- |
| `shell.Sheet`    | The page, below a gap at the top | The set of the page. It still works |
| `shell.TakeOver` | The whole screen                 | Nothing                             |
| `shell.Modal`    | The whole screen                 | The `rail` block of the modal       |
| `shell.Menu`     | The whole screen, or a column    | The set of the menu                 |

A surface grows from the button that opened it, and goes back into that button when it closes. The
menu comes in from the left. A surface has its final box from the start: only its `clip-path` and
its opacity change, so no layout runs while it moves.

The menu and the camera of the example have `@forceMount`: their content is text, so they stay
rendered while they are closed. The tap that opens one then changes only attributes, and its
motion starts in the same frame. The rail set of the camera has the steps of the flow as
`RailTabs`.

The camera does not wait for its data. `openCamera` sets `@open` in the task of the press, so the
button goes down and the surface grows from it at once. The surface shows a placeholder first, and
its content after a short time (an app has a call of the server there).

## The drill-down stack

Posts and Cafes each have a `ShellStack`. A row pushes a page: Posts, then a post, then its photos.
The page comes in from the right over the page before. The page under it keeps its scroll
position.

- With the rail in the strip, and with floating controls, Back takes the place of the menu button
  while the stack has depth. The menu button comes back at the root. The other controls do not
  move.
- With the phone open, the menu button floats on the page, so Back is the first control of the
  rail.
- On a desktop, Back is in the page: the title of the page before, over the title.
- Each section keeps its stack. A tab goes to its section as you left it. A press on the tab that
  is already chosen goes to the root.

The example keeps the open pages in tracked properties. An app with a router has nested routes
for them: see [App Shell](/components/app-shell.md#with-the-router).

## Each posture

| Posture                        | Controls | Menu button           | Main action         | Tabs          |
| ------------------------------ | -------- | --------------------- | ------------------- | ------------- |
| Closed, portrait               | Rail     | Top of the strip      | Bottom of the strip | In the strip  |
| Closed, landscape              | Rail     | Top of the strip      | Bottom of the strip | In the strip  |
| Open, landscape                | Rail     | Top left of the page  | Bottom of the strip | In the strip  |
| Open, portrait                 | Floating | Top left              | Bottom right        | Bottom right  |
| A phone, installed or in a tab | Floating | Top left              | Bottom right        | Bottom right  |
| A desktop                      | Bar      | In place (the header) | In place            | Standard tabs |

Closed in landscape, the strip is at the left when the phone is turned the other way. Safari on
the closed Duo has floating controls: the strip holds the buttons of Safari.

- **Closed in landscape has little room.** The rail is 466 px tall there. The controls have 359 px
  between the system clock and the bottom edge, and 307 px while the app captures. A menu button,
  a main action and three tabs use 272 px. With five tabs they need 364 px, and the rail makes
  each control smaller to fit. Keep the sets short in this posture, or show the steps in the
  content.
- **Floating controls are over the page.** They have `z-index: 9`. Keep a bar of the page that
  stays at the top at `z-index: 8` or less.
- **Open in landscape** has room for a list and a detail side by side: see `ShellSplit` in
  [App Shell](/components/app-shell.md#groups-a-split-and-a-locked-tab).

## A locked step

A tab of `RailTabs` can be locked: a step that the user cannot open yet. Give the tab `@locked`,
and tell the user why in `@onLocked`:

```gts
<RailTabs @label="Steps" @value={{this.step}} @onValueChange={{this.setStep}} @onLocked={{this.say}} as |tabs|>
  <tabs.Tab @value="shoot" @icon={{Camera}} @label="Shoot" />
  <tabs.Tab @value="post" @icon={{Send}} @label="Post" @locked={{this.noPhoto}} />
</RailTabs>
<p role="status">{{this.lockNote}}</p>
```

The locked tab is dim and has `aria-disabled`. A press, a touch in the strip, Enter and Space do
not change the value.

## Leave a route that owns a surface

When a route owns a modal and its rail set, close the modal first, and then change the route:
`await modal.close()`, then `router.transitionTo(…)`. The promise resolves when the exit motion
of the surface and of its rail set is done. A route change with no close removes the controls in
one frame. See [App Shell](/components/app-shell.md#close-then-change-the-route).

## A row with actions after it

Joinery has no component for a row that you pull to the left to show its actions. CSS does it,
with no script for the motion. The row is a scroll box with `scroll-snap`. Its link has the full
width, and the actions come after it, out of view:

```gts
<li class="post">
  <div class="post-swipe">
    <LinkTo @route="post" @model={{post.id}} class="post-link">{{post.title}}</LinkTo>
    <div class="post-actions"><Button>Archive</Button><Button>Delete</Button></div>
  </div>
</li>
```

```css
/* Not on .post-swipe: see the caution below. */
.post {
  content-visibility: auto;
  contain-intrinsic-size: auto 5.4rem;
}
.post-swipe {
  display: flex;
  overflow-x: auto;
  scroll-snap-type: x mandatory;
  scrollbar-width: none;
}
.post-link {
  flex: 0 0 100%;
  scroll-snap-align: start;
}
.post-actions {
  flex: none;
  scroll-snap-align: end;
}
```

**Caution:** do not put `content-visibility: auto` on the scroll box. In Safari, a scroll box
with `scroll-snap` and `content-visibility: auto` starts at its last snap point at random, so some
rows show their actions when the list opens. Put `content-visibility` on an element around the
scroll box, such as the list item. Chrome does not show this fault, so a test in Chrome does not
find it.

The actions are in the tab order while they are out of view. Focus on one of them scrolls it into
view.

## Frame times on the device

Add `?frames=1` to the address of the shell. The page then shows a small panel. For each press of
a control, it adds one line: the time from the press to the first frame of the motion, the longest
time between two frames, and the number of late frames. The Copy button copies the lines. The panel
sends nothing to a server.

In the repository, `node scripts/shell-frames.mjs` measures the same taps in a headless browser
with the sizes of the iPhone Duo.

## What the rail holds on the device

The rail can be empty on the device while a computer shows each control. `ShellReadout` is a debug
line for that fault. Put it in the content of the shell, and one screenshot from the device says
what the rail holds:

```gts
<shell.Main>
  {{outlet}}
  <ShellReadout />
</shell.Main>
```

```text
rail closedPortrait page in382 out466 | main*:5@400,216/v1 menu:2@400,216/h1 modal:0/h1
```

- After `rail`: the posture, the surface on top (`page` when none is open), `innerWidth` and
  `outerWidth`.
- Then one part for each rail set: its name, `*` when it is the set that shows, the number of its
  buttons, the left and the top of its first button, and its visibility (`v` or `h`) and opacity.

The line reads the DOM and the window again each 500 ms. A screen reader does not read it. Remove
it when you have the cause of the fault. In the example, add `?readout=1` to the address of the
shell to show it.

In a test, `stripFaults` of `ShellToolbarHarness` does the same check on the screen. It gives the
name of each control that is not in the strip, or is not the top element at its middle.

## The set of the menu

`ShellMenuItems` gives the rail its controls for the time that the menu is open. The example puts
the menu button and the main action in the same places as in the set of the page. A control with
the same name in the same place does not move when the set changes.

The menu has a rail set only when the phone is closed and the rail is in the strip. In each other
posture, `ShellMenuItems` renders nothing, and the menu is a column at the left of the page. The
block of the menu has `hasRailSet`, so the example shows a Close button of its own in the column.

When your menu is a [Sidebar](/components/sidebar.md), put `ShellMenuItems` anywhere in the shell.
The trigger of the sidebar is the first control of the set, and your controls come after it. When
your trigger has its own `@icon` and `@label`, give the same values to `@triggerIcon` and
`@triggerLabel` of the sidebar. The button then does not change or move when the menu opens:

```gts
<SidebarProvider as |sidebar|>
  <AppShell as |shell|>
    <shell.Toolbar><sidebar.Trigger @icon={{Menu}} @label="Menu" /></shell.Toolbar>
    <shell.Sidebar>
      <sidebar.Sidebar @triggerIcon={{Menu}} @triggerLabel="Menu">…</sidebar.Sidebar>
    </shell.Sidebar>
    <ShellMenuItems>
      <RailButton @icon={{Settings}} @label="Settings" {{on "click" this.settings}} />
      <RailAction @icon={{Camera}} @label="Camera" {{on "click" this.camera}} />
    </ShellMenuItems>
    <shell.Main>{{outlet}}</shell.Main>
  </AppShell>
</SidebarProvider>
```

## The context menu

`group.Menu` is the last button of a `RailGroup`. Its menu takes the place of the group: it starts
as the group and grows into its own shape. The other commands of the group are its first rows.
Escape, or a press outside the menu, closes it.

## Installation

No package exports the shells. Copy the file of the shell into your app. The Template tab shows it.
The shell uses `@ember-joinery/ember`, `@ember-joinery/primitives` and the icons of lucide:

```bash
pnpm add @ember-joinery/ember @ember-joinery/primitives lucide
```

The shell uses Tailwind utilities for its layout. See
[Installation](/getting-started/installation.md) for a Tailwind app. For the installed app, the
page needs the viewport of `SHELL_VIEWPORT` and the script of `SHELL_HEAD_SCRIPT` in its `<head>`.

## Files

| File                                | What it is                                                          |
| ----------------------------------- | ------------------------------------------------------------------- |
| `web-device-shell.gts`              | The page: the shell, its controls, its stacks and its four surfaces |
| `web-device-shell/frame-report.gts` | The panel of `?frames=1`. Remove it from your app                   |

## Accessibility

- The shell has one `<main>`. Each page of a stack has its title as an `<h1>`, and only the page
  on top of the section that shows is in the accessibility tree.
- A pushed page gets focus on its heading. After Back, focus is on the row that opened the page.
  Back is a button named `Back to` and the title of the page before. Escape does not go back.
- The first element is the link `Skip to main content`.
- Each control of the rail shows only its icon. Its name is its accessible name.
- Each surface is a dialog with a name. What is below it is inert. Escape closes it, and focus goes
  back to the button that opened it.
- The context menu has the `menu` role. The arrow keys, Home and End move between its rows.
- With `prefers-reduced-motion`, the surfaces and the controls fade. They do not grow or bounce.

## Testing

The test of the shell uses `AppShellHarness`, `ShellToolbarHarness`, `RailGroupHarness`,
`RailTabsHarness`, `RailActionHarness`, `ShellSurfaceHarness`, `ShellStackHarness` and
`ShellPageHarness`. `setupDevicePosture` puts the
test on the closed Duo. See the Test tab.

`POSTURE_INPUTS` has the sizes of each device, so a test does not copy the numbers:
`closedPortrait` (the page is 382 × 678 on a screen of 466 × 678), `openLandscape` (867 × 669 on
951 × 669), `phone` (390 × 844 in a browser tab, no strip) and `phoneInstalled` (the same phone
as the installed app) are four of them.

A click in a test is not a touch in the strip. On the phone, a touch in the strip has `<html>` as
its target, and the shell finds the control by its rectangle. `tap(control)` of
`ShellToolbarHarness` sends the touch as the phone does. `stripFaults` names each control that
such a touch cannot reach:

```gts
const rail = new AppShellHarness().shellToolbar
await rail.read('stripFaults').should.eql([])
await rail.tap(new RailActionHarness('camera').element)
```

With no strip, `floatingFaults` does the same check for the floating controls. It names each
control that is not the top element at its middle, such as a menu button under a bar of the page.
