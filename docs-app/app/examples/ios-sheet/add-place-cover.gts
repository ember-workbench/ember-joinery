import { Plus } from 'lucide'
import { Button, Icon, Input, Label, Sheet, Switch } from '@ember-joinery/ember'

/**
 * The button of the bar that opens the cover, and the cover: a modal sheet from the bottom as
 * high as the screen, with its own bar. It keeps clear of the safe areas itself, because it is
 * over the shell.
 */
<template>
  <Sheet as |cover|>
    <Button
      @variant="ghost"
      @size="icon"
      class="size-11"
      aria-label="Add a place"
      {{cover.trigger}}
    >
      <Icon @icon={{Plus}} />
    </Button>
    <cover.Content
      @side="bottom"
      @showCloseButton={{false}}
      class="mx-auto box-border h-dvh max-w-[30rem] gap-0 border-0 pt-[var(--jn-safe-top)] pr-[var(--jn-safe-right)] pb-[var(--jn-safe-bottom)] pl-[var(--jn-safe-left)]"
    >
      <div class="grid grid-cols-[1fr_auto_1fr] items-center border-b border-border px-2 py-1">
        <Button @variant="ghost" @size="sm" class="h-11 justify-self-start" {{cover.close}}>
          Cancel
        </Button>
        <cover.Title class="text-base">New place</cover.Title>
        <Button
          @variant="ghost"
          @size="sm"
          class="h-11 justify-self-end font-semibold"
          {{cover.close}}
        >
          Save
        </Button>
      </div>
      <cover.Description class="px-4 pt-4">
        Add a place that the map does not show.
      </cover.Description>
      <div class="flex flex-col gap-4 p-4">
        <div class="grid gap-2">
          <Label for="ios-sheet-place-name">Name</Label>
          <Input id="ios-sheet-place-name" class="h-11" placeholder="Cinder Coffee" />
        </div>
        <div class="grid gap-2">
          <Label for="ios-sheet-place-address">Address</Label>
          <Input id="ios-sheet-place-address" class="h-11" placeholder="14 Mill Lane" />
        </div>
        <Label class="flex min-h-11 items-center justify-between">
          Step-free access
          <Switch />
        </Label>
      </div>
    </cover.Content>
  </Sheet>
</template>
