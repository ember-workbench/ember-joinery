import { PanelLeft, Share } from 'lucide'
import { Button, Icon, TitleBar, WindowFrame } from '@ember-joinery/ember'

<template>
  {{! Joinery's own: shadcn/ui has no TitleBar. A mock window, so its controls are TrafficLights. }}
  <WindowFrame @titleId="title-bar-demo-title" class="max-w-xl" as |frame|>
    <frame.TitleBar>
      <TitleBar as |bar|>
        <bar.TrafficLights />
        <bar.Leading>
          <Button @variant="ghost" @size="icon-sm" aria-label="Toggle sidebar">
            <Icon @icon={{PanelLeft}} />
          </Button>
        </bar.Leading>
        <bar.Title id="title-bar-demo-title" @as="h2" @subtitle="3 messages">Inbox</bar.Title>
        <bar.Trailing>
          <Button @variant="ghost" @size="icon-sm" aria-label="Share">
            <Icon @icon={{Share}} />
          </Button>
        </bar.Trailing>
      </TitleBar>
    </frame.TitleBar>
    <frame.Body class="p-4 text-sm text-muted-foreground">
      Drag the bar to move the window in an Electron or Tauri app.
    </frame.Body>
  </WindowFrame>
</template>
