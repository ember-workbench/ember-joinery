# Camera Controls

Controls for a 3D camera that orbits a point. A drag turns the camera. A right drag, or a drag
with `Shift`, pans. The wheel and a two-finger pinch zoom. The keys and the toolbar's buttons
do each action too, so a user who cannot drag can use it.

shadcn/ui has no Camera Controls. This is Joinery's own. It renders nothing in 3D, and it has
no 3D dependency. It yields the camera's state, and a renderer applies it. For a WebGL scene,
use the [Scene](/components/scene.md) of `@ember-joinery/scene`. It uses the
[Gesture](/primitives/gesture.md) primitive.

<Example @name="camera-controls-demo" @title="Camera Controls" />

## Installation

```bash
pnpm add @ember-joinery/ember lucide
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add camera-controls
```

It also copies the components that it uses: Button and Icon.

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { CameraControls } from '@ember-joinery/ember'
```

## Usage

```gts
import { CameraControls } from '@ember-joinery/ember'
import { Scene } from '@ember-joinery/scene'

<template>
  <CameraControls @label="Chair" as |cc|>
    <cc.View class="h-80">
      <Scene @scene={{this.scene}} @state={{cc.state}} />
    </cc.View>
    <cc.Toolbar />
  </CameraControls>
</template>
```

Give the view an accessible name with `@label`. Give it a height with `class`. Without a height,
the view is 16rem tall.

The state is a `Camera3D`:

| Field       | What it is                                                                            |
| ----------- | ------------------------------------------------------------------------------------- |
| `target`    | The point that the camera looks at, `[x, y, z]`                                       |
| `azimuth`   | The turn around the vertical axis, in degrees. `0` is the front, `90` the right side. |
| `elevation` | The angle above the horizon, in degrees. `90` looks down from the top.                |
| `distance`  | The distance from the camera to the target, in scene units                            |

## Views and limits

`@presets` sets the toolbar's views. A preset sets only the fields that it gives. The default
views are Front, Top and Side. `@minDistance`, `@maxDistance`, `@minElevation` and
`@maxElevation` set the limits. Give `@state` and `@onChange` to keep the state in your app.

<Example @name="camera-controls-presets" @title="Views, limits and a controlled state" />

## RTL

The toolbar starts on the right. The arrow keys turn the camera in the direction that they
point, in both reading directions.

<Example @name="camera-controls-rtl" @title="RTL" @dir="rtl" />

## Keyboard interactions

The WAI-ARIA Authoring Practices have no pattern for a 3D camera. Joinery uses this one. Focus
the view with `Tab`. Then:

| Key                       | What it does                                         |
| ------------------------- | ---------------------------------------------------- |
| `ArrowLeft`, `ArrowRight` | Turns the camera left or right by `@orbitStep` (15°) |
| `ArrowUp`, `ArrowDown`    | Turns the camera up or down                          |
| `Shift` with an arrow     | Pans in that direction, by a tenth of the distance   |
| `+` or `=`                | Zooms in                                             |
| `-`                       | Zooms out                                            |
| `0` or `Home`             | Resets to `@defaultState`                            |

The toolbar's buttons do the same actions with one click each. This satisfies
[WCAG 2.2 SC 2.5.7 Dragging Movements](https://www.w3.org/WAI/WCAG22/Understanding/dragging-movements.html).
The toolbar is a WAI-ARIA toolbar. It has one tab stop. In it, the left and right arrows move
between the buttons, and `Home` and `End` go to the first and the last. A button at a limit is
`aria-disabled`, so it keeps its place and its focus.
The view has the role `group`, with the role description "3D view". The instructions and the
state describe it. The state is also an `<output>` with `aria-live="polite"`, for example
"Azimuth 30°, elevation 20°, distance 5". A screen reader reads each change.

## API Reference

### CameraControls

| Argument        | Type                 | Default                              | What it does                                      |
| --------------- | -------------------- | ------------------------------------ | ------------------------------------------------- |
| `@state`        | `Camera3D`           |                                      | The state, when your app controls it              |
| `@defaultState` | `Camera3D`           | azimuth 30, elevation 20, distance 5 | The first state, and the state that Reset goes to |
| `@onChange`     | `(Camera3D) => void` |                                      | Called with each new state                        |
| `@minDistance`  | `number`             | `0.5`                                | The closest distance                              |
| `@maxDistance`  | `number`             | `100`                                | The largest distance                              |
| `@minElevation` | `number`             | `-90`                                | The lowest elevation, in degrees                  |
| `@maxElevation` | `number`             | `90`                                 | The highest elevation, in degrees                 |
| `@presets`      | `CameraPreset[]`     | Front, Top, Side                     | The toolbar's views. `[]` shows none.             |
| `@orbitStep`    | `number`             | `15`                                 | The degrees of one arrow key or turn button       |
| `@label`        | `string`             |                                      | The view's accessible name                        |
| `@disabled`     | `boolean`            | `false`                              | No gestures, keys or buttons                      |
| `@name`         | `string`             |                                      | Its name, for `CameraControlsHarness`             |

A `CameraPreset` is `{ name, label, state }`. `state` is a part of a `Camera3D`.

It yields:

| Part or action                | What it is                                               |
| ----------------------------- | -------------------------------------------------------- |
| `View`                        | The view. Put the renderer in its block.                 |
| `Toolbar`                     | The buttons. Its block gets the toolbar's parts.         |
| `state`                       | The current state, for the renderer                      |
| `description`                 | The state as text                                        |
| `orbit(dAzimuth, dElevation)` | Turns the camera                                         |
| `pan(right, up)`              | Moves the target along the camera's axes, in scene units |
| `zoomIn`, `zoomOut`, `reset`  | The toolbar's actions                                    |
| `goTo(name)`                  | Moves to a preset                                        |
| `setState`                    | Asks for a new state                                     |

The view also has the state as `data-jn-azimuth`, `data-jn-elevation`, `data-jn-distance` and
`data-jn-target`.

### CameraControlsHarness

Import it from `@ember-joinery/test-support`.

| Member                   | What it does                                                  |
| ------------------------ | ------------------------------------------------------------- |
| `state`                  | The state, read from the view                                 |
| `description`            | The state as text                                             |
| `presets`                | The presets' names                                            |
| `press(key, modifiers?)` | Focuses the view and presses a key                            |
| `clickButton(name)`      | Clicks a toolbar button, such as `orbit-left`                 |
| `choosePreset(name)`     | Clicks a preset                                               |
| `drag(dx, dy, options?)` | Drags the view. `{ button: 2 }` or `{ shiftKey: true }` pans. |
| `wheel(deltaY)`          | Turns the wheel. A negative value zooms in.                   |
| `pinch(span, toSpan)`    | Pinches with two touch pointers                               |
