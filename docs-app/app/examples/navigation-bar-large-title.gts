import { Plus } from 'lucide'
import { Button, Icon, NavigationBar, NavigationBarLargeTitle } from '@ember-joinery/ember'

const CONTACTS = [
  'Ada Lovelace',
  'Alan Turing',
  'Annie Easley',
  'Barbara Liskov',
  'Dorothy Vaughan',
  'Edsger Dijkstra',
  'Frances Allen',
  'Grace Hopper',
  'Hedy Lamarr',
  'Jean Bartik',
  'Joan Clarke',
  'Katherine Johnson',
  'Margaret Hamilton',
  'Mary Jackson',
  'Radia Perlman',
  'Sophie Wilson',
  'Tim Berners-Lee',
]

<template>
  {{! Joinery's own: shadcn/ui has no navigation bar. The page scrolls under the bar. }}
  <main class="min-h-svh bg-background text-foreground">
    <NavigationBar @largeTitle={{true}} as |bar|>
      <bar.Title>Contacts</bar.Title>
      <bar.Trailing>
        <Button @variant="ghost" @size="icon-sm" aria-label="Add contact">
          <Icon @icon={{Plus}} />
        </Button>
      </bar.Trailing>
    </NavigationBar>
    <NavigationBarLargeTitle>Contacts</NavigationBarLargeTitle>
    <ul class="divide-y px-4">
      {{#each CONTACTS as |contact|}}
        <li class="py-3 text-sm">{{contact}}</li>
      {{/each}}
    </ul>
  </main>
</template>
