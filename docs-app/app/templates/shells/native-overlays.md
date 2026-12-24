# Native Overlays

How the overlays of a desktop or phone app map to Joinery's components, and which material
each one uses.

A native app has more overlays than a web page. It has panels that float, sheets on a window, and
menus that show the content behind them. Joinery has a component for each one. No overlay is glass
by default. Add the `jn-material` class and a `data-material` surface to the overlay's content. The
overlay then becomes glass where the app asks for glass (see
[Materials](/getting-started/materials.md)).

| Overlay               | Component                                                        | Surface                |
| --------------------- | ---------------------------------------------------------------- | ---------------------- |
| Utility panel         | [Window Frame](/components/window-frame.md), `@variant="panel"`  | `bar` on its title bar |
| HUD                   | [Window Frame](/components/window-frame.md), `@variant="hud"`    | `hud`                  |
| Window sheet          | [Dialog](/components/dialog.md)                                  | `sheet`                |
| Popover with an arrow | [Popover](/components/popover.md)                                | `popover`              |
| Menu bar              | [Menubar](/components/menubar.md)                                | `bar` on its bar       |
| Action sheet          | [Drawer](/components/drawer.md) from the bottom                  | `sheet`                |
| Confirmation, alert   | [Alert Dialog](/components/alert-dialog.md)                      | `sheet`                |
| Context menu          | [Context Menu](/components/context-menu.md)                      | `jn-menu-translucent`  |
| Full-screen cover     | [Sheet](/components/sheet.md) or [Dialog](/components/dialog.md) | none: it is content    |
| Translucent menu      | `jn-menu-translucent` on the Content of a menu                   | its own blur           |

An overlay's content is in the DOM where you put it. The browser shows it in the top layer. Thus, in
the DOM, the content is below the root of the app. It follows the `data-jn-material` attribute
of that root. Set the colour of a material with `--jn-material-color`, not with a background
class.

## Utility panel and HUD

A utility panel is a small window that stays over the document: a colour picker, a find panel.
A HUD is the same panel, dark in both colour schemes. Use a
[Window Frame](/components/window-frame.md) with `@variant="panel"` or `@variant="hud"`. The
frame is not modal, and it does not place itself. Put it in a fixed element.

```gts
import { Button, TitleBar, WindowFrame } from '@ember-joinery/ember'

<template>
  <div class="fixed end-4 top-16 z-40">
    <WindowFrame @variant="hud" @titleId="colours-title" as |frame|>
      <frame.TitleBar>
        <TitleBar as |bar|>
          <bar.Title id="colours-title" @as="h2">Colours</bar.Title>
        </TitleBar>
      </frame.TitleBar>
      <frame.Body class="flex flex-col gap-2 p-3 text-sm">
        <Button @variant="outline" @size="sm">Pick a colour</Button>
      </frame.Body>
    </WindowFrame>
  </div>
</template>
```

The HUD is a material by itself (the `hud` surface). It has the `dark` class. A panel is
opaque, and its [Title Bar](/components/title-bar.md) is a `bar` material. A panel is a region of
the page and holds no `<main>`. Thus the frame has a name here (`@titleId`).

## Window sheet

A window sheet is a dialog that belongs to one window. It is for a task that the user must finish or
cancel: Save, Export, Rename. Use a [Dialog](/components/dialog.md). Make its content the
`sheet` material.

```gts
import { Button, Dialog } from '@ember-joinery/ember'

<template>
  <Dialog as |d|>
    <Button @variant="outline" {{d.trigger}}>Export</Button>
    <d.Content class="jn-material" data-material="sheet" @showCloseButton={{false}}>
      <d.Header>
        <d.Title>Export the document</d.Title>
        <d.Description>Select a format, then select Export.</d.Description>
      </d.Header>
      <d.Footer>
        <Button @variant="outline" {{d.close}}>Cancel</Button>
        <Button {{on "click" this.export}}>Export</Button>
      </d.Footer>
    </d.Content>
  </Dialog>
</template>
```

A sheet has no close button in its corner: Cancel closes it, and so does `Escape`.

## Popover with an arrow

A popover shows controls for the element that the user selected. Its arrow points to that
element. Use a [Popover](/components/popover.md) with its `Arrow` part, and the `popover`
material.

```gts
import { Button, Popover } from '@ember-joinery/ember'

<template>
  <Popover as |p|>
    <Button @variant="outline" {{p.trigger}}>Text style</Button>
    <p.Content class="jn-material" data-material="popover">
      <p.Header>
        <p.Title>Text style</p.Title>
        <p.Description>The style of the selected text.</p.Description>
      </p.Header>
      <p.Arrow />
    </p.Content>
  </Popover>
</template>
```

The arrow is an SVG, so it has no blur. Give it the colour of the popover
(`class="fill-popover"`), or do not use it on glass.

## Menu bar

A desktop app in a browser window has no native menu bar. Use a
[Menubar](/components/menubar.md) in the bar at the top of the window. That bar is a part of a
[Title Bar](/components/title-bar.md), or the header of an
[App Shell](/components/app-shell.md). The bar is the material (`bar`), so the Menubar draws no
box of its own.

```gts
import { Menubar, TitleBar } from '@ember-joinery/ember'

<template>
  <TitleBar as |bar|>
    <bar.Leading>
      <Menubar class="border-0 bg-transparent shadow-none" as |menubar|>
        <menubar.Menu as |m|>
          <m.Trigger>File</m.Trigger>
          <m.Content class="jn-menu-translucent">
            <m.Item>
              New window
              <m.Shortcut>⌘N</m.Shortcut>
            </m.Item>
            <m.Separator />
            <m.Item>Print</m.Item>
          </m.Content>
        </menubar.Menu>
      </Menubar>
    </bar.Leading>
  </TitleBar>
</template>
```

In an Electron or Tauri app on macOS, use the system's native menu bar for the app's
commands. Keep this Menubar for Windows and Linux.

## Action sheet

An action sheet gives the user a few actions for one item, from the bottom of a phone's screen.
Use a [Drawer](/components/drawer.md), which comes from the bottom and follows the finger, with
the `sheet` material.

```gts
import { Button, Drawer } from '@ember-joinery/ember'

<template>
  <Drawer as |d|>
    <Button @variant="outline" {{d.trigger}}>Share</Button>
    <d.Content class="jn-material" data-material="sheet">
      <d.Header>
        <d.Title>Share the note</d.Title>
        <d.Description>Select how to share it.</d.Description>
      </d.Header>
      <d.Footer>
        <Button {{on "click" this.copyLink}}>Copy the link</Button>
        <Button @variant="outline" {{on "click" this.sendMail}}>Send by email</Button>
        <Button @variant="outline" {{d.close}}>Cancel</Button>
      </d.Footer>
    </d.Content>
  </Drawer>
</template>
```

On a desktop, use a [Dropdown Menu](/components/dropdown-menu.md) for the same actions.

## Confirmation and alert

A confirmation asks before an action that the user cannot undo. An alert tells the user about a
problem. The two are an [Alert Dialog](/components/alert-dialog.md). It is modal, and a click
outside does not close it. Focus starts on Cancel. Use `@size="sm"` for the narrow form
with centred text.

```gts
import { AlertDialog, Button } from '@ember-joinery/ember'

<template>
  <AlertDialog as |d|>
    <Button @variant="outline" {{d.trigger}}>Delete</Button>
    <d.Content @size="sm" class="jn-material" data-material="sheet">
      <d.Header>
        <d.Title>Delete the note?</d.Title>
        <d.Description>You cannot undo this action.</d.Description>
      </d.Header>
      <d.Footer>
        <d.Cancel>Cancel</d.Cancel>
        <d.Action {{on "click" this.delete}}>Delete</d.Action>
      </d.Footer>
    </d.Content>
  </AlertDialog>
</template>
```

## Context menu

A context menu opens where the user clicks with the secondary button. On a phone, it opens after a
long press. Use a [Context Menu](/components/context-menu.md).

```gts
import { ContextMenu } from '@ember-joinery/ember'

<template>
  <ContextMenu as |c|>
    <c.Trigger>{{@note.title}}</c.Trigger>
    <c.Content class="jn-menu-translucent">
      <c.Item>Open</c.Item>
      <c.Item>Rename</c.Item>
      <c.Separator />
      <c.Item @variant="destructive">Delete</c.Item>
    </c.Content>
  </ContextMenu>
</template>
```

## Full-screen cover

A full-screen cover takes the place of the whole screen for one task. An example is a new message on
a phone. Use a [Sheet](/components/sheet.md) from the bottom with the full height.

```gts
import { Button, Sheet } from '@ember-joinery/ember'

<template>
  <Sheet as |s|>
    <Button {{s.trigger}}>New message</Button>
    <s.Content @side="bottom" class="h-dvh">
      <s.Header>
        <s.Title>New message</s.Title>
        <s.Description>Write the message, then select Send.</s.Description>
      </s.Header>
    </s.Content>
  </Sheet>
</template>
```

A cover is content, not navigation: it stays opaque. A [Dialog](/components/dialog.md) with
the classes `h-dvh max-w-none rounded-none` on its content is the same cover without the slide
from the bottom.

## Translucent menus

The Content of a [Dropdown Menu](/components/dropdown-menu.md), a
[Context Menu](/components/context-menu.md) and a [Menubar](/components/menubar.md) menu takes
the `jn-menu-translucent` class. The menu then has a fill of 70%, and it blurs what is behind it.
The highlight of an item is a tint of the text colour.

```gts
import { Button, DropdownMenu } from '@ember-joinery/ember'

<template>
  <DropdownMenu as |m|>
    <Button @variant="outline" {{m.trigger}}>Sort</Button>
    <m.Content class="jn-menu-translucent">
      <m.Item>Name</m.Item>
      <m.Item>Date</m.Item>
      <m.Item>Size</m.Item>
    </m.Content>
  </DropdownMenu>
</template>
```

This class is upstream's translucent menu, not a Joinery material. It does not follow
`data-jn-material`: the menu is translucent in each place where you add the class. Do not add
`jn-material` to the same Content, because the two use the `::before` of the element.

## Accessibility

- A material does not change the role or the keyboard pattern of an overlay. Each component
  keeps its own: see its page.
- Text on glass must stay readable. Use the main text colour on a material, not the muted
  colour. A material is opaque when the user asks for less transparency or for more contrast.
- `jn-menu-translucent` does not follow those settings of the user. Use it only where the
  content behind the menu is calm.
- A HUD is dark in both colour schemes: the components in it use the dark tokens.
