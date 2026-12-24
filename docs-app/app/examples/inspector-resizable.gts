import { Inspector } from '@ember-joinery/ember'

<template>
  {{! Joinery's own. The line before the pane is a separator: drag it, or use the arrow keys. }}
  <Inspector
    @resizable={{true}}
    @defaultWidth={{224}}
    @minWidth={{160}}
    @maxWidth={{320}}
    @compactBreakpoint={{480}}
    @cookieName={{false}}
    class="h-72 w-full max-w-2xl rounded-lg border"
    as |inspector|
  >
    <inspector.Content>
      <div class="flex items-center justify-between border-b p-2">
        <h3 class="ps-2 text-sm font-semibold">Photo</h3>
        <inspector.Trigger />
      </div>
      <p class="p-4 text-sm text-muted-foreground">The pane is from 160 to 320 pixels wide.</p>
    </inspector.Content>
    <inspector.Pane @label="Photo details" as |pane|>
      <pane.Header><pane.Title>Details</pane.Title></pane.Header>
      <pane.Body><p class="text-sm">4032 × 3024, 2.1 MB</p></pane.Body>
    </inspector.Pane>
  </Inspector>
</template>
