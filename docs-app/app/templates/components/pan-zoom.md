# Pan Zoom

A view that pans and zooms its content: a floor plan, a map, a diagram or a large image. A drag,
the wheel and a two-finger pinch move it. The keys and the toolbar's buttons do each action too,
so a user who cannot drag can use it.

shadcn/ui has no Pan Zoom. This is Joinery's own. It uses the
[Gesture](/primitives/gesture.md) primitive, which the [Camera Controls](/components/camera-controls.md)
component also uses.

<Example @name="pan-zoom-demo" @title="Pan Zoom" />

## Installation

```bash
pnpm add @ember-joinery/ember lucide
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add pan-zoom
```

It also copies the components that it uses: Button and Icon.

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { PanZoom } from '@ember-joinery/ember'
```

## Usage

```gts
import { PanZoom } from '@ember-joinery/ember'

<template>
  <PanZoom @label="Floor plan" class="h-80" as |pz|>
    <pz.Content>
      <img src="/plan.svg" alt="Floor plan" />
    </pz.Content>
    <pz.Toolbar />
  </PanZoom>
</template>
```

Give the view an accessible name with `@label`. Give it a height with `class`. Without a height,
the view is 16rem tall. The content keeps its own size, and the view clips it.

## Controlled

Give `@state` and `@onChange` to keep the state in your app. The state is
`{ x, y, zoom }`: `x` and `y` are the content's offset in CSS pixels, and `zoom` is its scale.
`@minZoom`, `@maxZoom` and `@step` set the limits and the distance of one arrow key.

<Example @name="pan-zoom-controlled" @title="Controlled" />

## RTL

The toolbar starts on the right. The arrow keys and the pan buttons move the view in the
direction that they point, in both reading directions.

<Example @name="pan-zoom-rtl" @title="RTL" @dir="rtl" />

## Keyboard interactions

Focus the view with `Tab`. Then:

| Key                    | What it does                                |
| ---------------------- | ------------------------------------------- |
| `ArrowLeft`            | Shows more of the left side (moves `@step`) |
| `ArrowRight`           | Shows more of the right side                |
| `ArrowUp`, `ArrowDown` | Show more of the top or of the bottom       |
| `+` or `=`             | Zooms in around the centre                  |
| `-`                    | Zooms out around the centre                 |
| `0`                    | Resets to `@defaultState`                   |

The toolbar's buttons do the same actions with one click each. This satisfies
[WCAG 2.2 SC 2.5.7 Dragging Movements](https://www.w3.org/WAI/WCAG22/Understanding/dragging-movements.html).
The toolbar is a WAI-ARIA toolbar. It has one tab stop. In it, the left and right arrows move
between the buttons, and `Home` and `End` go to the first and the last. A button at a limit is
`aria-disabled`, so it keeps its place and its focus.
The zoom level is an `<output>` with `aria-live="polite"`, so a screen reader reads each change.

## API Reference

### PanZoom

| Argument        | Type                 | Default                   | What it does                                          |
| --------------- | -------------------- | ------------------------- | ----------------------------------------------------- |
| `@state`        | `Camera2D`           |                           | The state, when your app controls it                  |
| `@defaultState` | `Camera2D`           | `{ x: 0, y: 0, zoom: 1 }` | The first state, and the state that Reset goes to     |
| `@onChange`     | `(Camera2D) => void` |                           | Called with each new state                            |
| `@minZoom`      | `number`             | `0.25`                    | The smallest zoom                                     |
| `@maxZoom`      | `number`             | `8`                       | The largest zoom                                      |
| `@step`         | `number`             | `40`                      | How far an arrow key or a pan button moves, in pixels |
| `@label`        | `string`             |                           | The view's accessible name                            |
| `@disabled`     | `boolean`            | `false`                   | No gestures, keys or buttons                          |
| `@name`         | `string`             |                           | Its name, for `PanZoomHarness` (`data-test-jn-name`)  |

It yields:

| Part or action                      | What it is                                                         |
| ----------------------------------- | ------------------------------------------------------------------ |
| `Content`                           | The view. Put the content in its block. Attributes go on the view. |
| `Toolbar`                           | The buttons and the zoom level. Its block gets the toolbar's parts |
| `state`                             | The current state                                                  |
| `zoomIn`, `zoomOut`, `fit`, `reset` | The toolbar's actions                                              |
| `pan(dx, dy)`                       | Moves the view: a positive `dx` shows more of the right side       |
| `setState`                          | Asks for a new state                                               |

The component sets the content's transform through the CSSOM, so a strict Content Security
Policy allows it.

### PanZoomHarness

Import it from `@ember-joinery/test-support`.

| Member                   | What it does                                 |
| ------------------------ | -------------------------------------------- |
| `state`, `zoom`          | The state, read from the content's transform |
| `zoomLevel`              | The zoom level's text, such as `Zoom 125%`   |
| `label`, `instructions`  | The view's name and its description          |
| `press(key, modifiers?)` | Focuses the view and presses a key           |
| `clickButton(name)`      | Clicks a toolbar button, such as `zoom-in`   |
| `drag(dx, dy, options?)` | Drags the view and lets go                   |
| `wheel(deltaY)`          | Turns the wheel. A negative value zooms in.  |
| `pinch(span, toSpan)`    | Pinches with two touch pointers              |
