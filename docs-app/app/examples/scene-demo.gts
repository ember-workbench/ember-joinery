import { CameraControls } from '@ember-joinery/ember'
import { Scene } from '@ember-joinery/scene'
import {
  AmbientLight,
  BoxGeometry,
  DirectionalLight,
  GridHelper,
  Mesh,
  MeshStandardMaterial,
  Scene as ThreeScene,
} from 'three'

/** A box on a grid, lit from above. */
function makeScene(): ThreeScene {
  const scene = new ThreeScene()
  const box = new Mesh(
    new BoxGeometry(1.5, 1.5, 1.5),
    new MeshStandardMaterial({ color: 0xb45309 }),
  )
  box.position.y = 0.75
  scene.add(box, new GridHelper(8, 8), new AmbientLight(0xffffff, 0.6))
  const sun = new DirectionalLight(0xffffff, 1.5)
  sun.position.set(3, 5, 4)
  scene.add(sun)
  return scene
}

const scene = makeScene()
const START = {
  target: [0, 0.75, 0] as [number, number, number],
  azimuth: 30,
  elevation: 25,
  distance: 6,
}

<template>
  <CameraControls
    @label="A box on a grid"
    @name="box"
    @defaultState={{START}}
    class="w-full max-w-xl"
    as |cc|
  >
    <cc.View class="h-72">
      <Scene @name="box" @scene={{scene}} @state={{cc.state}} />
    </cc.View>
    <cc.Toolbar />
  </CameraControls>
</template>
