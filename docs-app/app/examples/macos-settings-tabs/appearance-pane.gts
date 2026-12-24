import { Switch } from '@ember-joinery/ember'
import { Choice, Group, Row } from './settings-group.gts'
import { ACCENTS, TEXT_SIZES, THEMES } from './data.ts'

<template>
  <div class="flex flex-col gap-6">
    <Group @label="Colours">
      <Row @label="Theme" @for="macos-settings-tabs-theme">
        <Choice @id="macos-settings-tabs-theme" @options={{THEMES}} @value="system" />
      </Row>
      <Row @label="Accent colour" @for="macos-settings-tabs-accent">
        <Choice @id="macos-settings-tabs-accent" @options={{ACCENTS}} @value="blue" />
      </Row>
    </Group>
    <Group @label="Text and motion">
      <Row @label="Text size" @for="macos-settings-tabs-text">
        <Choice @id="macos-settings-tabs-text" @options={{TEXT_SIZES}} @value="medium" />
      </Row>
      <Row @label="Reduce motion" @for="macos-settings-tabs-motion">
        <Switch id="macos-settings-tabs-motion" />
      </Row>
      <Row @label="Show the sidebar icons in colour" @for="macos-settings-tabs-icons">
        <Switch id="macos-settings-tabs-icons" @defaultChecked={{true}} />
      </Row>
    </Group>
  </div>
</template>
