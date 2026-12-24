import { CameraControls } from '@ember-joinery/ember'
import { Scene } from '@ember-joinery/scene'

<template>
  <CameraControls @label="Engine" @name="engine" class="w-full max-w-xl" as |cc|>
    <cc.View class="h-48">
      <Scene
        @name="engine"
        @state={{cc.state}}
        @fallback="This browser cannot show the 3D engine. Use the parts list below."
      />
    </cc.View>
    <cc.Toolbar />
  </CameraControls>
</template>
