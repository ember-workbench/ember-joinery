import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Button, SplitView, type SplitViewLayout } from '@ember-joinery/ember'

const PROJECTS = ['Website', 'Mobile app', 'Design system']

/** The sidebar is narrower in the medium layout, as in two panes on a tablet. */
const sidebarWidth = (layout: SplitViewLayout) => (layout === 'medium' ? 192 : 256)

<template>
  {{! Joinery's own. Under 600px the sidebar is a menu over the detail. From 600px to 1024px
      the two panes are side by side, with a narrow sidebar. From 1024px the sidebar has its
      full width. }}
  <SplitView
    @compactBreakpoint={{600}}
    @expandedBreakpoint={{1024}}
    @compactMode="overlay"
    @resizable={{false}}
    @cookieName={{false}}
    class="h-72 w-full rounded-lg border"
    as |view|
  >
    <view.Sidebar @label="Projects" @defaultWidth={{sidebarWidth view.layout}}>
      <div class="flex flex-col gap-1 p-3">
        {{#each PROJECTS as |project|}}
          <Button
            @variant="ghost"
            @size="sm"
            class="justify-start"
            {{on "click" (fn view.showColumn "detail")}}
          >{{project}}</Button>
        {{/each}}
      </div>
    </view.Sidebar>
    <view.Detail @label="Website">
      <div class="flex items-center gap-2 border-b p-2">
        <view.SidebarToggle @label="Projects" />
        <h3 class="text-sm font-semibold">Website</h3>
      </div>
      <p class="p-4 text-sm text-muted-foreground">The layout is {{view.layout}}.</p>
    </view.Detail>
  </SplitView>
</template>
