import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Button, Inspector, type InspectorLayout } from '@ember-joinery/ember'

/** The pane is a sheet in the compact and the medium layout, so chips take its place. */
const isSheet = (layout: InspectorLayout) => layout !== 'expanded'

<template>
  {{! Joinery's own. Under 600px the pane is a sheet from the bottom. From 600px to 1024px it
      is a sheet from the side, and chips show its facts. From 1024px it is beside the
      content. }}
  <Inspector
    @compactBreakpoint={{600}}
    @expandedBreakpoint={{1024}}
    @cookieName={{false}}
    class="h-64 w-full rounded-lg border"
    as |inspector|
  >
    <inspector.Content>
      <div class="flex items-center justify-between border-b p-2">
        <h3 class="ps-2 text-sm font-semibold">Quarterly report</h3>
        <inspector.Trigger />
      </div>
      {{#if (isSheet inspector.layout)}}
        <div class="flex flex-wrap gap-2 px-4 pt-4">
          <Button @variant="outline" @size="xs" {{on "click" (fn inspector.setOpen true)}}>12 pages</Button>
          <Button @variant="outline" @size="xs" {{on "click" (fn inspector.setOpen true)}}>3 authors</Button>
        </div>
      {{/if}}
      <p class="p-4 text-sm text-muted-foreground">The layout is {{inspector.layout}}.</p>
    </inspector.Content>
    <inspector.Pane @label="Document" as |pane|>
      <pane.Header><pane.Title>Document</pane.Title></pane.Header>
      <pane.Body><p class="text-sm">12 pages, 3 authors, 3,480 words.</p></pane.Body>
    </inspector.Pane>
  </Inspector>
</template>
