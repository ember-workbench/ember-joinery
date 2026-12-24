import { Inspector } from '@ember-joinery/ember'

<template>
  {{! Joinery's own. The inspector is narrower than its breakpoint, so the pane is a sheet. }}
  <Inspector @cookieName={{false}} class="h-56 w-full max-w-xs rounded-lg border" as |inspector|>
    <inspector.Content>
      <div class="flex items-center justify-between border-b p-2">
        <h3 class="ps-2 text-sm font-semibold">Photo</h3>
        <inspector.Trigger />
      </div>
      <p class="p-4 text-sm text-muted-foreground">The button opens the inspector in a sheet.</p>
    </inspector.Content>
    <inspector.Pane @label="Photo details" as |pane|>
      <pane.Header><pane.Title>Details</pane.Title></pane.Header>
      <pane.Body><p class="text-sm">4032 × 3024, 2.1 MB</p></pane.Body>
    </inspector.Pane>
  </Inspector>
</template>
