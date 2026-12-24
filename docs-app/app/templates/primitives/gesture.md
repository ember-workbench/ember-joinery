# Gesture

The pointer gestures of a view that moves a camera: a press, a drag, and a two-finger pinch,
and the wheel. One Switchyard chart, `GestureMachine`, turns the events into calls to its host.
The host turns each call into a new camera state. [Pan Zoom](/components/pan-zoom.md) and
[Camera Controls](/components/camera-controls.md) use it.

It also holds the camera types, `Camera2D` and `Camera3D`, and the pure functions that move
and clamp them.

<Example @name="gesture-headless" @title="A headless view that a drag moves" />

## Usage

```gts
import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import {
  DEFAULT_CAMERA_2D,
  gesture,
  gestureMachine,
  pan2D,
  transform2D,
  type Camera2D,
} from '@ember-joinery/primitives/gesture'

class View extends Component {
  @tracked camera: Camera2D = DEFAULT_CAMERA_2D

  machine = gestureMachine(this, {
    drag: (dx, dy) => (this.camera = pan2D(this.camera, dx, dy)),
    zoom: () => {},
  })

  <template>
    <div {{gesture this.machine}}>
      <div {{transform2D this.camera}}>…</div>
    </div>
  </template>
}
```

`gestureMachine(owner, host)` starts the machine and stops it when `owner` is destroyed.

## The chart

| State      | What it means                                  |
| ---------- | ---------------------------------------------- |
| `Idle`     | No pointer is down                             |
| `Pressed`  | One pointer is down. It has not moved 3px yet. |
| `Dragging` | One pointer moves the camera                   |
| `Pinching` | Two pointers move and zoom the camera          |

A press that does not move 3px is a click, and does not call the host. A third pointer is
ignored. A drag with the middle or the right button, or with `Shift`, sets `pan: true` on the
drag's input. A 3D host pans for it, and orbits for the others.

## API

| Export                                   | What it does                                                                                            |
| ---------------------------------------- | ------------------------------------------------------------------------------------------------------- |
| `GestureMachine`, `GestureState`         | The chart and its states                                                                                |
| `gestureMachine(owner, host)`            | A started machine. The host has `drag`, `zoom` and `end?`.                                              |
| `{{gesture machine}}`                    | Sends the element's pointer and wheel events to the machine. Options: `disabled`, `preventContextMenu`. |
| `{{transform2D camera}}`                 | Sets a 2D camera's transform through the CSSOM                                                          |
| `{{elementRef register}}`                | Calls `register(element)` on insert, and `register(null)` on removal                                    |
| `Camera2D`                               | `{ x, y, zoom }`                                                                                        |
| `Camera3D`                               | `{ target: [x, y, z], azimuth, elevation, distance }`, angles in degrees                                |
| `clamp2D`, `pan2D`, `zoom2D`, `fit2D`    | Move and clamp a 2D camera                                                                              |
| `clamp3D`, `orbit3D`, `dolly3D`, `pan3D` | Move and clamp a 3D camera                                                                              |
| `cameraPosition(camera)`                 | Where a 3D camera is, from its target, angles and distance                                              |

The `gesture` modifier sets `touch-action: none` on the element, so the browser does not
scroll the page during a drag. It captures each pointer, so a drag that leaves the element
continues.

## Accessibility

A drag is not enough. Give each action a key and a button too
([WCAG 2.2 SC 2.5.7](https://www.w3.org/WAI/WCAG22/Understanding/dragging-movements.html)).
The components that use this primitive do that.
