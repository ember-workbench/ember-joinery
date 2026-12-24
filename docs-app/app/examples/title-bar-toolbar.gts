import { Archive, Reply, Trash2 } from 'lucide'
import { Button, Icon, Input, TitleBar, Toolbar, WindowFrame } from '@ember-joinery/ember'

<template>
  <WindowFrame @titleId="title-bar-toolbar-title" class="max-w-2xl" as |frame|>
    <frame.TitleBar>
      <TitleBar as |bar|>
        <bar.TrafficLights />
        <bar.Title id="title-bar-toolbar-title" @as="h2">Mail</bar.Title>
        <bar.Center>
          <Toolbar @size="sm" aria-label="Message" as |t|>
            <Button @variant="ghost" @size="icon-sm" aria-label="Reply" {{t.item}}>
              <Icon @icon={{Reply}} />
            </Button>
            <Button @variant="ghost" @size="icon-sm" aria-label="Archive" {{t.item}}>
              <Icon @icon={{Archive}} />
            </Button>
            <t.Separator />
            <Button @variant="ghost" @size="icon-sm" aria-label="Delete" {{t.item}}>
              <Icon @icon={{Trash2}} />
            </Button>
          </Toolbar>
        </bar.Center>
        <bar.Trailing>
          <Input type="search" aria-label="Search" placeholder="Search" class="h-8 w-40" />
        </bar.Trailing>
      </TitleBar>
    </frame.TitleBar>
    <frame.Body class="p-4 text-sm text-muted-foreground">
      The arrow keys move between the toolbar's controls.
    </frame.Body>
  </WindowFrame>
</template>
