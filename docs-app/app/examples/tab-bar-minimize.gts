import { House, Inbox, Play, Settings } from 'lucide'
import { Icon, TabBar } from '@ember-joinery/ember'

const LINES = Array.from({ length: 40 }, (_, index) => `Message ${index + 1}`)

<template>
  {{! Joinery's own. A whole screen: scroll the list down and the bar gets smaller. }}
  <div class="h-dvh overflow-y-auto bg-muted text-foreground">
    <ul class="flex flex-col gap-2 p-4 pb-24 text-sm">
      {{#each LINES as |line|}}
        <li class="rounded-lg bg-background p-3">{{line}}</li>
      {{/each}}
    </ul>
    <TabBar @variant="floating" @minimizeOnScroll={{true}} as |bar|>
      <bar.Accessory>
        <Icon @icon={{Play}} class="size-4" />
        <span class="truncate">Morning mix</span>
      </bar.Accessory>
      <bar.Item @href="#home" @current={{true}}><Icon @icon={{House}} /><span>Home</span></bar.Item>
      <bar.Item @href="#inbox"><Icon @icon={{Inbox}} /><span>Inbox</span></bar.Item>
      <bar.Item @href="#settings"><Icon @icon={{Settings}} /><span>Settings</span></bar.Item>
      <bar.Search @href="#search" />
    </TabBar>
  </div>
</template>
