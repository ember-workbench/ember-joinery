import { Bell, House, Inbox } from 'lucide'
import { Icon, TabBar } from '@ember-joinery/ember'

<template>
  {{! Joinery's own. A count, a text and a dot. }}
  <div class="w-full max-w-sm overflow-hidden rounded-xl border bg-background text-foreground">
    <TabBar as |bar|>
      <bar.Item @href="#home" @current={{true}}><Icon @icon={{House}} /><span>Home</span></bar.Item>
      <bar.Item @href="#inbox" @badge={{3}}><Icon @icon={{Inbox}} /><span>Inbox</span></bar.Item>
      <bar.Item @href="#chat" @badge="99+" @badgeLabel="More than 99 unread">
        <Icon @icon={{Inbox}} /><span>Chat</span>
      </bar.Item>
      <bar.Item @href="#alerts" @badge={{true}}><Icon @icon={{Bell}} /><span
        >Alerts</span></bar.Item>
    </TabBar>
  </div>
</template>
