# Settings

A sidebar in a dialog: settings, a section at a time.

<Example @name="sidebar-13" @title="sidebar-13" @block={{true}} @blockHeight={{930}} />

The dialog opens when the page opens, as upstream's does (`useState(true)`). If you close it, its
button opens it again. From the `md` breakpoint up, a [Sidebar](/components/sidebar.md) that does
not collapse lists the sections. A [Breadcrumb](/components/breadcrumb.md) and the section's
panel are next to it. Pick 375 to see the dialog without the sidebar.

## Installation

Blocks are not in a package. Copy the block's files into your app. Its Template tab shows every
file, and Copy takes them all. The block uses
`@ember-joinery/ember` and lucide's icons:

```bash
pnpm add @ember-joinery/ember lucide
```

It also uses Tailwind's utilities for its layout, as upstream's does. See
[Installation](/getting-started/installation.md) for a Tailwind app.

## Files

| File                             | What it is                                                                     |
| -------------------------------- | ------------------------------------------------------------------------------ |
| `sidebar-13.gts`                 | The page: the dialog's button, centred                                         |
| `sidebar-13/settings-dialog.gts` | `SettingsDialog`: a [Dialog](/components/dialog.md) around a `SidebarProvider` |

The panel holds upstream's placeholders, ten muted boxes, for your settings. The
[live demo](https://ember-workbench.dev/joinery/demo/#/settings) opens the same dialog from the
dashboard's Settings link. There, each section is a link of its own.

## Accessibility

- The dialog's title names it "Settings", and its description describes it. Both are visually
  hidden (`sr-only`), as upstream's are.
- The panel scrolls, so it can take focus (`tabindex="0"`), and the keyboard can scroll it.
  Upstream's panel cannot take focus, which fails WCAG 2.2's Keyboard criterion. The dialog
  focuses the first element in it that takes focus, except a link, as Radix's does. Thus, it
  opens with focus on the panel. Upstream's dialog opens with focus on its close button.

## Testing

The block's test drives it with `DialogHarness`, `SidebarHarness` and `BreadcrumbHarness`, as a
page object (see its Test tab).

## Upstream

shadcn/ui's [`sidebar-13`](https://ui.shadcn.com/blocks/sidebar#sidebar-13) block, "A sidebar in
a dialog", from `apps/v4/registry/bases/radix/blocks/sidebar-13` at shadcn-ui/ui@8ab2771, in the
Nova style. It is the settings block of the four Joinery ports.
