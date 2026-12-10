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
menu comes in from the left.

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

| File                   | What it is                                              |
| ---------------------- | ------------------------------------------------------- |
| `web-device-shell.gts` | The page: the shell, its controls and its four surfaces |

## Accessibility

- The shell has one `<main>` and one `<h1>`.
- The first element is the link `Skip to main content`.
- Each control of the rail shows only its icon. Its name is its accessible name.
- Each surface is a dialog with a name. What is below it is inert. Escape closes it, and focus goes
  back to the button that opened it.
- The context menu has the `menu` role. The arrow keys, Home and End move between its rows.
- With `prefers-reduced-motion`, the surfaces and the controls fade. They do not grow or bounce.

## Testing

The test of the shell uses `AppShellHarness`, `ShellToolbarHarness`, `RailGroupHarness`,
`RailTabsHarness`, `RailActionHarness` and `ShellSurfaceHarness`. `setupDevicePosture` puts the
test on the closed Duo. See the Test tab.
