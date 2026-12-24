import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Button, SplitView } from '@ember-joinery/ember'

<template>
  {{! Joinery's own. The view is narrower than its breakpoint, so it shows one column at a time. }}
  <SplitView @cookieName={{false}} class="h-72 w-full max-w-xs rounded-lg border" as |view|>
    <view.Sidebar @label="Settings">
      <div class="flex flex-col gap-1 p-3">
        <Button
          @variant="ghost"
          @size="sm"
          class="justify-start"
          {{on "click" (fn view.showColumn "detail")}}
        >Notifications</Button>
      </div>
    </view.Sidebar>
    <view.Detail @label="Notifications">
      <div class="flex items-center gap-2 border-b p-2">
        <view.BackButton @label="Settings" />
        <h3 class="text-sm font-semibold">Notifications</h3>
      </div>
      <p class="p-4 text-sm text-muted-foreground">The back button goes to the list.</p>
    </view.Detail>
  </SplitView>
</template>
