import { modifier } from 'ember-modifier'
import { CameraControls, type Camera3D } from '@ember-joinery/ember'

/**
 * A CSS 3D cube that follows the camera, as a stand-in for a renderer: CameraControls renders
 * nothing in 3D. For a WebGL scene, use the Scene of @ember-joinery/scene.
 */
const orient = modifier((element: HTMLElement, [state]: [Camera3D]) => {
  const scale = 5 / state.distance
  element.style.transform = `scale(${scale}) rotateX(${-state.elevation}deg) rotateY(${-state.azimuth}deg)`
})

const FACES = [
  { name: 'Front', transform: 'translateZ(48px)' },
  { name: 'Back', transform: 'rotateY(180deg) translateZ(48px)' },
  { name: 'Right', transform: 'rotateY(90deg) translateZ(48px)' },
  { name: 'Left', transform: 'rotateY(-90deg) translateZ(48px)' },
  { name: 'Top', transform: 'rotateX(90deg) translateZ(48px)' },
  { name: 'Bottom', transform: 'rotateX(-90deg) translateZ(48px)' },
]

const face = modifier((element: HTMLElement, [transform]: [string]) => {
  element.style.transform = transform
})

<template>
  <CameraControls @label="Cube" @name="cube" class="w-full max-w-xl" as |cc|>
    <cc.View class="flex h-72 items-center justify-center [perspective:600px]">
      <div class="relative size-24 [transform-style:preserve-3d]" {{orient cc.state}}>
        {{#each FACES as |f|}}
          <div
            class="absolute inset-0 flex items-center justify-center rounded-sm border border-primary bg-primary/80 text-sm font-medium text-primary-foreground [backface-visibility:hidden]"
            aria-hidden="true"
            {{face f.transform}}
          >{{f.name}}</div>
        {{/each}}
      </div>
    </cc.View>
    <cc.Toolbar />
  </CameraControls>
</template>
