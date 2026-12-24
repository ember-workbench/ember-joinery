import { Ellipsis } from 'lucide'
import { Button, Icon, NavigationBar } from '@ember-joinery/ember'

<template>
  {{! Joinery's own: shadcn/ui has no navigation bar. A screen that edits: Cancel and Done. }}
  <article class="w-full max-w-sm overflow-hidden rounded-xl border">
    <NavigationBar @scrollEdge="hard" as |bar|>
      <bar.Leading>
        <Button @variant="ghost" @size="sm">Cancel</Button>
      </bar.Leading>
      <bar.Title>New contact</bar.Title>
      <bar.Trailing>
        <Button @variant="ghost" @size="icon-sm" aria-label="More">
          <Icon @icon={{Ellipsis}} />
        </Button>
        <Button @size="sm">Done</Button>
      </bar.Trailing>
    </NavigationBar>
    <p class="p-4 text-sm text-muted-foreground">Name, phone and email.</p>
  </article>
</template>
