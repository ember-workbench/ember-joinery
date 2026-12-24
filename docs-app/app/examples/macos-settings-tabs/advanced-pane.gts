import { Button, Input, Switch } from '@ember-joinery/ember'
import { Group, Row } from './settings-group.gts'

<template>
  <div class="flex flex-col gap-6">
    <Group @label="Network">
      <Row @label="Use the proxy of the system" @for="macos-settings-tabs-system-proxy">
        <Switch id="macos-settings-tabs-system-proxy" @defaultChecked={{true}} />
      </Row>
      <Row @label="Proxy" @for="macos-settings-tabs-proxy">
        <Input
          id="macos-settings-tabs-proxy"
          placeholder="proxy.example:8080"
          class="h-8 w-44 max-md:h-11"
        />
      </Row>
    </Group>
    <Group @label="Data">
      <Row @label="Send anonymous usage data" @for="macos-settings-tabs-usage">
        <Switch id="macos-settings-tabs-usage" />
      </Row>
      <Row @label="Keep the history for 30 days" @for="macos-settings-tabs-history">
        <Switch id="macos-settings-tabs-history" @defaultChecked={{true}} />
      </Row>
    </Group>
    <div class="flex flex-wrap gap-2">
      <Button @variant="outline" @size="sm" class="max-md:h-11">Clear the cache</Button>
      <Button @variant="outline" @size="sm" class="max-md:h-11">Reset all settings</Button>
    </div>
  </div>
</template>
