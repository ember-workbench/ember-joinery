import { House, Inbox, Settings } from 'lucide'
import { Icon, TabBar } from '@ember-joinery/ember'

const LINES = Array.from({ length: 12 }, (_, index) => `Message ${index + 1}`)

<template>
  {{! Joinery's own. A tablet's bar: a centred capsule at the top. }}
  <div class="h-96 w-full overflow-y-auto rounded-xl border bg-muted text-foreground">
    <TabBar @placement="top" as |bar|>
      <bar.Item @href="#home" @current={{true}}><Icon @icon={{House}} /><span>Home</span></bar.Item>
      <bar.Item @href="#inbox"><Icon @icon={{Inbox}} /><span>Inbox</span></bar.Item>
      <bar.Item @href="#settings"><Icon @icon={{Settings}} /><span>Settings</span></bar.Item>
    </TabBar>
    <ul class="flex flex-col gap-2 p-4 text-sm">
      {{#each LINES as |line|}}
        <li class="rounded-lg bg-background p-3">{{line}}</li>
      {{/each}}
    </ul>
  </div>
</template>
