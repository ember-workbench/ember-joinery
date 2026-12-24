import { Button, TitleBar, WindowFrame } from '@ember-joinery/ember'

<template>
  <div class="flex w-full max-w-xl flex-col gap-6">
    {{! A real app: the bar keeps 78px at the start for the native controls, and draws none. }}
    <WindowFrame @titleId="title-bar-controls-start" as |frame|>
      <frame.TitleBar>
        <TitleBar @name="start" @controls="start" as |bar|>
          <bar.Title id="title-bar-controls-start" @as="h2">Room for native controls</bar.Title>
          <bar.Trailing data-no-drag>
            <Button @variant="ghost" @size="sm">Done</Button>
          </bar.Trailing>
        </TitleBar>
      </frame.TitleBar>
    </WindowFrame>
    {{! A mock window: decorative controls, here with the inactive look. }}
    <WindowFrame @titleId="title-bar-controls-mock" @inactive={{true}} as |frame|>
      <frame.TitleBar>
        <TitleBar @name="mock" @inactive={{true}} as |bar|>
          <bar.TrafficLights />
          <bar.Title id="title-bar-controls-mock" @as="h2">Inactive mock window</bar.Title>
        </TitleBar>
      </frame.TitleBar>
    </WindowFrame>
  </div>
</template>
