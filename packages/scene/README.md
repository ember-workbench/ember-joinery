# @ember-joinery/scene

A [Three.js](https://threejs.org/) scene for Ember, an opt-in add-on to
[Joinery](https://ember-workbench.dev/joinery/). Its camera follows the state of Joinery's
`CameraControls`. When the browser has no WebGL, it shows a message in place of the drawing,
and the controls stay.

```bash
npm install @ember-joinery/scene @ember-joinery/ember three @switchyard-ts/core @switchyard-ts/ember @real-enums/core
```

`three` is a peer dependency. For TypeScript, also install `@types/three`. It ships no CSS of
its own: `@ember-joinery/ember`'s `joinery.css` styles its parts, as it does every Joinery
component.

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

`applyCamera(camera, state)` points any Three.js `PerspectiveCamera` the way a `Camera3D` says,
for a renderer of your own. Its harness, `SceneHarness`, is in
`@ember-joinery/scene/test-support`.

Full documentation: the Scene page of the guide at
**https://ember-workbench.dev/joinery/guide/**.
