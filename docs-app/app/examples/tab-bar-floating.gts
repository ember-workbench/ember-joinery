import { House, Inbox, Play, Settings } from 'lucide'
import { Icon, TabBar } from '@ember-joinery/ember'

const LINES = Array.from({ length: 12 }, (_, index) => `Message ${index + 1}`)

<template>
  {{! Joinery's own. The bar is in the scroll container, so the content shows around it. }}
  <div class="h-96 w-full max-w-sm overflow-y-auto rounded-xl border bg-muted text-foreground">
    <ul class="flex flex-col gap-2 p-4 pb-24 text-sm">
      {{#each LINES as |line|}}
        <li class="rounded-lg bg-background p-3">{{line}}</li>
      {{/each}}
    </ul>
    <TabBar @variant="floating" as |bar|>
      <bar.Accessory>
        <Icon @icon={{Play}} class="size-4" />
        <span class="truncate">Now playing: Morning mix</span>
      </bar.Accessory>
      <bar.Item @href="#home" @current={{true}}><Icon @icon={{House}} /><span>Home</span></bar.Item>
      <bar.Item @href="#inbox"><Icon @icon={{Inbox}} /><span>Inbox</span></bar.Item>
      <bar.Item @href="#settings"><Icon @icon={{Settings}} /><span>Settings</span></bar.Item>
      <bar.Search @href="#search" />
    </TabBar>
  </div>
</template>
