# Scene

A 3D view, drawn by [Three.js](https://threejs.org/) with WebGL. Its camera follows
[Camera Controls](/components/camera-controls.md). When the browser cannot draw with WebGL,
it shows a message in place of the drawing, and the controls stay.

shadcn/ui has no Scene. This is Joinery's own. It is in the opt-in add-on
`@ember-joinery/scene`, so an app that does not use it does not install Three.js.

<Example @name="scene-demo" @title="Scene" />

## Installation

```bash
pnpm add @ember-joinery/scene @ember-joinery/ember three
```

`three` is a peer dependency. For TypeScript, also install `@types/three`. The add-on is not
copyable with `npx ember-joinery add`: install the package. Its CSS is in `joinery.css`, so
you import nothing more.

```gts
import { Scene } from '@ember-joinery/scene'
```

## Usage

```gts
import { CameraControls } from '@ember-joinery/ember'
import { Scene } from '@ember-joinery/scene'
import { BoxGeometry, Mesh, MeshNormalMaterial, Scene as ThreeScene } from 'three'

const scene = new ThreeScene()
scene.add(new Mesh(new BoxGeometry(), new MeshNormalMaterial()))

<template>
  <CameraControls @label="A box" as |cc|>
    <cc.View class="h-80">
      <Scene @scene={{scene}} @state={{cc.state}} />
    </cc.View>
    <cc.Toolbar />
  </CameraControls>
</template>
```

Put the scene in the view of Camera Controls. The scene fills the view. It draws one frame for
each change of the state, and one for each change of size. It does not draw a frame on each
animation frame. To animate the scene, change the state, or draw from your own loop.

`applyCamera(camera, state)` points a Three.js `PerspectiveCamera` the way a `Camera3D` says.
Use it with a renderer of your own.

## Fallback

When the browser has no WebGL, the scene shows a message. Give `@fallback` to change it. The
message is in a `<p>`, so a screen reader reads it. The toolbar of Camera Controls stays, and
it still changes the state.

<Example @name="scene-fallback" @title="Fallback" />

## Accessibility

A drawing has no text for a screen reader. Inside Camera Controls, the view has a name, and
the state describes it, so the canvas is hidden from assistive technology. On its own, give the
scene `@label`: the canvas then has the role `img` and that name. Describe what the scene shows
in the page's text too.

## API Reference

### Scene

| Argument          | Type                        | Default                              | What it does                                        |
| ----------------- | --------------------------- | ------------------------------------ | --------------------------------------------------- |
| `@scene`          | `THREE.Scene`               | An empty scene                       | What to draw                                        |
| `@state`          | `Camera3D`                  | azimuth 30, elevation 20, distance 5 | The camera's state, from Camera Controls            |
| `@fallback`       | `string`                    | "3D view is not available. …"        | The text that it shows with no WebGL                |
| `@fov`            | `number`                    | `50`                                 | The camera's vertical field of view, in degrees     |
| `@label`          | `string`                    |                                      | The canvas's accessible name, when it is on its own |
| `@createRenderer` | `(canvas) => SceneRenderer` | A `WebGLRenderer`                    | Makes the renderer. Throw to show the fallback.     |
| `@onRender`       | `(camera) => void`          |                                      | Called after each frame                             |
| `@name`           | `string`                    |                                      | Its name, for `SceneHarness`                        |

| Export                       | What it does                                                          |
| ---------------------------- | --------------------------------------------------------------------- |
| `applyCamera(camera, state)` | Points a `PerspectiveCamera` at the state's target, from its position |
| `fitCamera(camera, w, h)`    | Sets the camera's aspect ratio and projection                         |
| `hasWebGL()`                 | Whether the browser can make a WebGL context                          |
| `messages`                   | The add-on's built-in strings, for a translation catalog              |

### SceneHarness

Import it from `@ember-joinery/scene/test-support`. It does not read pixels. Test the camera
with `applyCamera`, and the fallback with the harness. A test browser with no GPU shows the
fallback.

| Member         | What it does                  |
| -------------- | ----------------------------- |
| `isAvailable`  | Whether it draws with WebGL   |
| `hasFallback`  | Whether it shows the fallback |
| `fallbackText` | The fallback's text           |
| `canvas`       | The canvas that it draws on   |
