import { Button, TitleBar, WindowFrame } from '@ember-joinery/ember'

<template>
  <div class="flex flex-wrap items-start justify-center gap-8">
    <WindowFrame @name="panel" @variant="panel" @titleId="window-frame-panel-title" as |frame|>
      <frame.TitleBar>
        <TitleBar as |bar|>
          <bar.TrafficLights />
          <bar.Title id="window-frame-panel-title" @as="h2">Inspector</bar.Title>
        </TitleBar>
      </frame.TitleBar>
      <frame.Body class="flex flex-col gap-2 p-3 text-sm">
        <p class="text-muted-foreground">Width 320, height 200</p>
        <Button @variant="outline" @size="sm">Reset</Button>
      </frame.Body>
    </WindowFrame>
    <WindowFrame @name="hud" @variant="hud" @titleId="window-frame-hud-title" as |frame|>
      <frame.TitleBar>
        <TitleBar as |bar|>
          <bar.Title id="window-frame-hud-title" @as="h2">Colours</bar.Title>
        </TitleBar>
      </frame.TitleBar>
      <frame.Body class="flex flex-col gap-2 p-3 text-sm">
        <p class="text-muted-foreground">Opacity 80%</p>
        <Button @variant="outline" @size="sm">Pick a colour</Button>
      </frame.Body>
    </WindowFrame>
  </div>
</template>
