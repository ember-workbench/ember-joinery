import { Switch } from '@ember-joinery/ember'
import { Choice, Group, Row } from './settings-group.gts'
import { LANGUAGES, WEEK_STARTS } from './data.ts'

<template>
  <div class="flex flex-col gap-6">
    <Group @label="Startup">
      <Row @label="Open at login" @for="macos-settings-tabs-login">
        <Switch id="macos-settings-tabs-login" @defaultChecked={{true}} />
      </Row>
      <Row @label="Open the windows of the last session" @for="macos-settings-tabs-restore">
        <Switch id="macos-settings-tabs-restore" />
      </Row>
    </Group>
    <Group @label="Language and region">
      <Row @label="Language" @for="macos-settings-tabs-language">
        <Choice @id="macos-settings-tabs-language" @options={{LANGUAGES}} @value="en" />
      </Row>
      <Row @label="First day of the week" @for="macos-settings-tabs-week">
        <Choice @id="macos-settings-tabs-week" @options={{WEEK_STARTS}} @value="monday" />
      </Row>
    </Group>
  </div>
</template>
