import { Input, Label, Switch } from '@ember-joinery/ember'

/** The Arrange tab of the inspector: the size and the place of the selected object. */
<template>
  <div class="flex flex-col gap-3 pt-2 text-sm">
    <div class="grid grid-cols-2 gap-3">
      <div class="flex flex-col gap-1.5">
        <Label for="macos-inspector-width">Width</Label>
        <Input id="macos-inspector-width" type="number" value="640" class="h-8 max-md:h-11" />
      </div>
      <div class="flex flex-col gap-1.5">
        <Label for="macos-inspector-height">Height</Label>
        <Input id="macos-inspector-height" type="number" value="360" class="h-8 max-md:h-11" />
      </div>
      <div class="flex flex-col gap-1.5">
        <Label for="macos-inspector-x">X</Label>
        <Input id="macos-inspector-x" type="number" value="48" class="h-8 max-md:h-11" />
      </div>
      <div class="flex flex-col gap-1.5">
        <Label for="macos-inspector-y">Y</Label>
        <Input id="macos-inspector-y" type="number" value="120" class="h-8 max-md:h-11" />
      </div>
    </div>
    <div class="flex flex-col gap-1.5">
      <Label for="macos-inspector-rotation">Rotation</Label>
      <Input
        id="macos-inspector-rotation"
        type="number"
        min="0"
        max="359"
        value="0"
        class="h-8 max-md:h-11"
      />
    </div>
    <div class="flex min-h-8 items-center justify-between gap-3 max-md:min-h-11">
      <Label for="macos-inspector-lock">Lock position</Label>
      <Switch id="macos-inspector-lock" />
    </div>
  </div>
</template>
