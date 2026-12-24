import { ChevronLeft } from 'lucide'
import { Button, Icon, NavigationBar } from '@ember-joinery/ember'

<template>
  {{! Joinery's own: shadcn/ui has no navigation bar. In an article, as one screen of an app. }}
  <article class="w-full max-w-sm overflow-hidden rounded-xl border">
    <NavigationBar as |bar|>
      <bar.Leading>
        <Button @variant="ghost" @size="sm">
          <Icon @icon={{ChevronLeft}} data-icon="inline-start" class="jn-rtl-flip" />
          Contacts
        </Button>
      </bar.Leading>
      <bar.Title>Ada Lovelace</bar.Title>
      <bar.Trailing>
        <Button @variant="ghost" @size="sm">Edit</Button>
      </bar.Trailing>
    </NavigationBar>
    <p class="p-4 text-sm text-muted-foreground">The first programmer.</p>
  </article>
</template>
