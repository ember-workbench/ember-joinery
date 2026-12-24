import { Button, TitleBar, Toolbar, WindowFrame } from '@ember-joinery/ember'

<template>
  <div class="flex w-full max-w-xl flex-col gap-6">
    <WindowFrame @titleId="title-bar-variants-unified" as |frame|>
      <frame.TitleBar>
        <TitleBar @name="unified" as |bar|>
          <bar.TrafficLights />
          <bar.Title id="title-bar-variants-unified" @as="h2">Unified</bar.Title>
          <bar.Trailing><Button @variant="ghost" @size="sm">Edit</Button></bar.Trailing>
        </TitleBar>
      </frame.TitleBar>
    </WindowFrame>
    <WindowFrame @titleId="title-bar-variants-compact" as |frame|>
      <frame.TitleBar>
        <TitleBar @name="compact" @variant="unified-compact" as |bar|>
          <bar.TrafficLights />
          <bar.Title id="title-bar-variants-compact" @as="h2">Unified compact</bar.Title>
          <bar.Trailing><Button @variant="ghost" @size="xs">Edit</Button></bar.Trailing>
        </TitleBar>
      </frame.TitleBar>
    </WindowFrame>
    <WindowFrame @titleId="title-bar-variants-expanded" as |frame|>
      <frame.TitleBar>
        <TitleBar @name="expanded" @variant="expanded" as |bar|>
          <bar.TrafficLights />
          <bar.Title id="title-bar-variants-expanded" @as="h2">Expanded</bar.Title>
          <bar.Toolbar>
            <Toolbar @size="sm" aria-label="Document" as |t|>
              <Button @variant="ghost" @size="sm" {{t.item}}>New</Button>
              <Button @variant="ghost" @size="sm" {{t.item}}>Open</Button>
              <Button @variant="ghost" @size="sm" {{t.item}}>Save</Button>
            </Toolbar>
          </bar.Toolbar>
        </TitleBar>
      </frame.TitleBar>
    </WindowFrame>
  </div>
</template>
