import { Hand, MousePointer, Pencil, Square } from 'lucide'
import { Button, Icon, Toolbar } from '@ember-joinery/ember'

<template>
  {{! A vertical toolbar: a column, and the up and down arrows move along it. }}
  <Toolbar @orientation="vertical" aria-label="Tools" class="rounded-lg border p-1" as |t|>
    <Button @variant="ghost" @size="icon" aria-label="Select" {{t.item}}>
      <Icon @icon={{MousePointer}} />
    </Button>
    <Button @variant="ghost" @size="icon" aria-label="Pan" {{t.item}}>
      <Icon @icon={{Hand}} />
    </Button>
    <t.Separator />
    <Button @variant="ghost" @size="icon" aria-label="Draw" {{t.item}}>
      <Icon @icon={{Pencil}} />
    </Button>
    <Button @variant="ghost" @size="icon" aria-label="Rectangle" {{t.item}}>
      <Icon @icon={{Square}} />
    </Button>
  </Toolbar>
</template>
