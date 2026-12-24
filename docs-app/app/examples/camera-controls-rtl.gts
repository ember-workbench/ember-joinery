import { CameraControls, type CameraPreset } from '@ember-joinery/ember'

const PRESETS: CameraPreset[] = [
  { name: 'front', label: 'أمام', state: { azimuth: 0, elevation: 0 } },
  { name: 'top', label: 'أعلى', state: { azimuth: 0, elevation: 90 } },
]

<template>
  <div dir="rtl" class="w-full max-w-xl">
    <CameraControls @label="نموذج" @name="model" @presets={{PRESETS}} as |cc|>
      <cc.View class="flex h-48 items-center justify-center">
        <p class="text-sm text-foreground" aria-hidden="true">{{cc.state.azimuth}}°</p>
      </cc.View>
      <cc.Toolbar />
    </CameraControls>
  </div>
</template>
