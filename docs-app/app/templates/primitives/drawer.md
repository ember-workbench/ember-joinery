# Drawer

The headless part under Joinery's [Drawer](/components/drawer.md): vaul's Drawer (1.1.2, the
base of shadcn's), with no styles. It is a [Dialog](/primitives/dialog.md) with gestures. It
also covers ember-primitives' `Drawer`.

<Example @name="drawer-headless" @title="A headless drawer" />

## Usage

```gts
import { Drawer } from '@ember-joinery/primitives/drawer'

<template>
  <Drawer @direction="bottom" as |d|>
    <d.Trigger>Move goal</d.Trigger>
    <d.Overlay class="overlay" />
    <d.Content class="panel">
      <d.Handle class="handle" />
      <d.Title>Move goal</d.Title>
      <d.Description>Set your daily activity goal.</d.Description>
      <d.Close>Done</d.Close>
    </d.Content>
  </Drawer>
</template>
```

It does everything that a [Dialog](/primitives/dialog.md) does. The content is in the top layer.
Escape and a press on the overlay close it. Focus moves in and goes back. A modal drawer (the
default) makes the page inert and locks its scroll. As vaul's does, it also has these:

- **A drag moves it.** A pointer that goes down on the content and moves along its axis drags
  it. The overlay fades as it goes. If you let go past `@closeThreshold` of its size (a
  quarter), or fast (over 0.4px a millisecond), it closes. Otherwise it springs back. If you
  drag it the other way, it gives a little and springs back.
- **Content can scroll.** A drawer from the top or bottom does not drag in the first half second
  after it opens. It also does not drag while text is selected, or from an element with
  `data-vaul-no-drag` (or inside one). It also does not drag while a scrolling element under the
  pointer is not at its top.
- **Snap points.** `@snapPoints` gives it places to rest (`[0.25, '355px', 1]`). A drag stops at
  the nearest one, and a fast drag goes to the next one. A tap on `d.Handle` moves it to the
  next one.
- **The page behind** scales back with `@shouldScaleBackground`. A drawer that opens from
  `d.Nested` steps this one back.
- **It is not dismissible** with `@dismissible={{false}}`: nothing of its own closes it.

### Its CSS

The gestures set inline transforms through the CSSOM, which a strict Content Security Policy
allows. Its slides, and its position at its snap points, come from vaul's own CSS. That CSS uses
the `data-vaul-*` attributes that the parts render. Joinery's `joinery.css` ships it, with the
rules that right to left needs. Import that file, or write your own rules for those attributes.
The example above uses it.

### Directions

`@direction` is `top`, `right`, `bottom` (the default) or `left`. Left and right are the inline
start and end, as Joinery's styled Drawer places them with `start-0` and `end-0`. Thus, right to
left, a `left` drawer is on the right. It drags and slides as a drawer on the right does. To
match, place yours with logical properties (`inset-inline-start`).

### Focus

When it opens, focus goes to the content itself (`tabindex="-1"`), not its first field. Thus a
phone's keyboard does not open over it. `@autoFocus={{true}}` focuses the first focusable
element instead, as a Dialog does. vaul leaves focus where it was. But then focus would stay on
an element of Joinery's inert page.

### ember-primitives' Drawer

| ember-primitives                | Joinery                                                            |
| ------------------------------- | ------------------------------------------------------------------ |
| `<Drawer as \|d\|>`, `d.Drawer` | `<Drawer as \|d\|>`, `d.Content` (with `d.Overlay`)                |
| `d.open`, `d.close`, `d.isOpen` | `d.open`, `(fn d.setOpen false)`, `d.isOpen`                       |
| `@open`                         | `@open` with `@onOpenChange`, or `@defaultOpen`                    |
| `d.focusOnClose`                | Built in: focus goes back to the trigger, or to where it was       |
| `@onClose(returnValue)`         | `@onClose(returnValue)`, from a `<form method="dialog">` inside it |

## API

### Drawer

It takes a [Dialog](/primitives/dialog.md)'s arguments (`@open`, `@defaultOpen`,
`@onOpenChange`, `@modal`, `@onClose`, `@name`). It also takes vaul's, which the styled
[Drawer](/components/drawer.md#api-reference)'s page lists: `@direction`, `@dismissible`,
`@snapPoints`, `@activeSnapPoint` (with `@defaultActiveSnapPoint` and
`@onActiveSnapPointChange`), `@fadeFromIndex`, `@snapToSequentialPoint`, `@closeThreshold`,
`@scrollLockTimeout`, `@handleOnly`, `@shouldScaleBackground`, `@setBackgroundColorOnScale`,
`@noBodyStyles`, `@autoFocus`, `@repositionInputs`, `@fixed`, `@onDrag`, `@onRelease` and
`@onAnimationEnd`.

It renders an element with `display: contents` and yields:

| Yield                                          | What it is                                                          |
| ---------------------------------------------- | ------------------------------------------------------------------- |
| `Trigger`, `Overlay`, `Content`, `Title`, …    | A Dialog's parts; the content and overlay with vaul's attributes    |
| `Handle`                                       | vaul's Handle: a `<div>`, hidden from screen readers                |
| `Nested`                                       | A Drawer nested in this one                                         |
| `trigger`, `close`, `title`, `description`     | The parts' modifiers, for your own elements                         |
| `handle`                                       | The handle's modifier (`preventCycle=true` stops taps cycling)      |
| `isOpen`, `isModal`, `isDragging`, `direction` | Its state                                                           |
| `activeSnapPoint`, `setActiveSnapPoint`        | The snap point it rests at, and a function that moves it            |
| `open`, `toggle`, `setOpen`, `returnValue`     | As a Dialog's; `setOpen` closes it whether or not it is dismissible |

### Handle

| Argument        | Type      | Default | What it does                                  |
| --------------- | --------- | ------- | --------------------------------------------- |
| `@preventCycle` | `boolean` | `false` | A tap does not move it to the next snap point |

A tap on the handle moves it to the next snap point. After the last one, a tap closes it, if it
is dismissible. A double tap, or a long press, is not a tap. With `@handleOnly`, a drag starts
only here.

### Not ported

vaul's `container` has no use here: the content is in the top layer, not a portal. Joinery does
not port its iOS Safari workarounds either: `disablePreventScroll`, `preventScrollRestoration`,
and a fixed `<body>` while it is open. The overlay's [scroll lock](/primitives/scroll-lock.md)
locks the scroll of the page.

## Testing

`DrawerHarness` drives the drawer, as it drives the styled one. See
[Drawer](/components/drawer.md#testing).
