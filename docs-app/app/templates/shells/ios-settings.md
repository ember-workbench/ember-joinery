# iOS settings

A phone settings screen: inset groups of rows, switches, and rows that push a screen.

<Example @name="ios-settings" @title="ios-settings" @block={{true}} @blockHeight={{760}} />

The shell is an [App Shell](/components/app-shell.md) in its fullscreen mode. It has a
[Navigation Stack](/components/navigation-stack.md) and a
[Navigation Bar](/components/navigation-bar.md) with a large title. The content is a column of
groups. A group is a rounded box of rows with a line between them. It has a header above it and a
note below it.

A row is an [Item](/components/item.md). It has a [Switch](/components/switch.md), a value, or a
value and a chevron that pushes a screen. That screen is a [Radio Group](/components/radio-group.md)
of the values. The last action is destructive, and an [Alert Dialog](/components/alert-dialog.md)
confirms it. Pick 375 to see the shell on a phone. Press Glass to see the shell as glass.

## Installation

No package exports the shells. Copy the files of the shell into your app. The Template tab shows
each file. The Copy button copies all the files. The shell uses `@ember-joinery/ember`,
`@ember-joinery/primitives` and the icons of lucide:

```bash
pnpm add @ember-joinery/ember @ember-joinery/primitives lucide
```

The shell uses Tailwind utilities for its layout. See
[Installation](/getting-started/installation.md) for a Tailwind app.

The shell avoids the safe areas of the device (`--jn-safe-top` and the others). These values are 0
until the page covers the full screen. To make the page cover the full screen, add
`viewport-fit=cover` to the viewport `<meta>` of your app. That is the work of the app, not of the
shell.

## Files

| File                              | What it is                                                           |
| --------------------------------- | -------------------------------------------------------------------- |
| `ios-settings.gts`                | The page: the shell, the stack, the bar, the groups, and the state   |
| `ios-settings/settings-group.gts` | `SettingsGroup`: the box of rows, its header and its note            |
| `ios-settings/settings-row.gts`   | `SettingsRow`: a row that pushes, labels a control, or shows a value |
| `ios-settings/choice-screen.gts`  | The screen that a row pushes: the values of one setting              |
| `ios-settings/data.ts`            | The sample data: the settings and their values at the start          |

`SettingsGroup` takes `@title`, `@note` and `@header={{false}}` (the title is then only the
name of the group for assistive technology). `SettingsRow` has three forms. With `@onPush` it
is a link with the value and a chevron. With a block, it is a `<label>` round the control in the
block. Thus a press on the row operates the control. With neither it shows `@title` and `@value`.

The page keeps the values and the switches in tracked properties. It keeps the setting whose screen
shows in `choice`.

## Phone mode

The shell is the phone mode: it has one layout, the layout of a phone. On a window wider than 30rem,
the same layout is a centred column 30rem wide. The column has a border at each side.

Each row is 44px high or more. A row with a switch is the label of the switch, so the full row is
the touch target. A row with a chevron pushes its screen, and Back returns to the settings. The
alert is in the centre of the screen.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your
app (see [Materials](/getting-started/materials.md)). The navigation bar is a material. The shell is
fullscreen, so the groups scroll under the bar. The bar is clear while the large title shows, where
the browser has scroll-driven animations. The groups are content: they use `bg-card` and stay
opaque.

## With the router

In an app with a router, each screen of values is a nested route. Give the stack `@root` in
place of `@depth` and `@onBack`. Give a row a `LinkTo`:

```gts
// app/templates/settings.gts
<NavigationStack @root="settings" as |stack|>
  <NavigationBar as |bar|>
    <bar.Leading><stack.BackButton @label="Settings" class="h-11" /></bar.Leading>
    <bar.Title>{{this.title}}</bar.Title>
  </NavigationBar>
  {{outlet}}
</NavigationStack>
```

In `SettingsRow`, replace `@onPush` with `@route`. Render the link form as a `LinkTo` with
the `asItem` modifier (see [Item](/components/item.md)):
`<LinkTo @route={{@route}} {{asItem size="sm"}}>`. It then needs no `click` listener.

## Accessibility

- The shell has one `<main>` and one `<h1>`: the `Title` of the navigation bar. The large title
  is a visual copy, with `aria-hidden`.
- The first element is the link `Skip to main content`.
- The `<main>` scrolls, so it is in the tab order and the arrow keys scroll it.
- After a push or a pop, the content starts at its top and focus goes to the `<main>`. The
  control that had focus is not there after the change.
- Each group is a region with its title as its name. The header of a group is an `<h2>`.
- A switch gets its name from its row, which is its `<label>`. The values of a setting are a
  radio group with the name of the setting. The arrow keys move between the values.
- The destructive action opens an alert dialog. Focus starts on Cancel, and Escape cancels.
- The headers and the notes use `text-muted-foreground` on the background of the page, not on
  a tint. Thus they keep the contrast that WCAG AA requires.
- The chevron of a row points the other way where the text runs right to left.

## Testing

The test of the shell uses `AppShellHarness` as a page object. The children of the page object are
`NavigationStackHarness`, `NavigationBarHarness` and `AlertDialogHarness`. The test also uses
`ItemHarness` for the rows, `SwitchHarness` and `RadioGroupHarness`. See the Test tab.
