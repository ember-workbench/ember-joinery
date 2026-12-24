import { Inspector } from '@ember-joinery/ember'

<template>
  {{! Joinery's own: shadcn/ui has no Inspector. As SwiftUI's inspector, a pane after the content. }}
  <Inspector
    @compactBreakpoint={{480}}
    @cookieName={{false}}
    class="h-72 w-full max-w-2xl rounded-lg border"
    style="--inspector-width: 14rem"
    as |inspector|
  >
    <inspector.Content>
      <div class="flex items-center justify-between border-b p-2">
        <h3 class="ps-2 text-sm font-semibold">Quarterly report</h3>
        <inspector.Trigger />
      </div>
      <p class="p-4 text-sm text-muted-foreground">The button opens and closes the inspector.</p>
    </inspector.Content>
    <inspector.Pane as |pane|>
      <pane.Header><pane.Title>Document</pane.Title></pane.Header>
      <pane.Body>
        <dl class="grid grid-cols-2 gap-2 text-sm">
          <dt class="text-muted-foreground">Pages</dt>
          <dd>12</dd>
          <dt class="text-muted-foreground">Words</dt>
          <dd>3,480</dd>
        </dl>
      </pane.Body>
    </inspector.Pane>
  </Inspector>
</template>
