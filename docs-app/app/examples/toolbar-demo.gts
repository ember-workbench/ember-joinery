import { Bold, Italic, Link, Redo, Underline, Undo } from 'lucide'
import { Button, Icon, Toolbar } from '@ember-joinery/ember'

<template>
  {{! Joinery's own: shadcn/ui has no Toolbar. Two groups, a separator, and an action at the end. }}
  <Toolbar aria-label="Text formatting" class="w-full max-w-lg rounded-lg border p-1" as |t|>
    <t.Group aria-label="History">
      <Button @variant="ghost" @size="icon" aria-label="Undo" {{t.item}}>
        <Icon @icon={{Undo}} />
      </Button>
      <Button @variant="ghost" @size="icon" aria-label="Redo" disabled {{t.item focusable=false}}>
        <Icon @icon={{Redo}} />
      </Button>
    </t.Group>
    <t.Separator />
    <t.Group aria-label="Style">
      <Button @variant="ghost" @size="icon" aria-label="Bold" {{t.item}}>
        <Icon @icon={{Bold}} />
      </Button>
      <Button @variant="ghost" @size="icon" aria-label="Italic" {{t.item}}>
        <Icon @icon={{Italic}} />
      </Button>
      <Button @variant="ghost" @size="icon" aria-label="Underline" {{t.item}}>
        <Icon @icon={{Underline}} />
      </Button>
    </t.Group>
    <t.Spacer />
    <Button @variant="outline" @size="sm" {{t.item}}><Icon @icon={{Link}} />Share</Button>
  </Toolbar>
</template>
