import { Badge, Card } from '@ember-joinery/ember'
import { DOCKS, STATS } from './data.ts'

// The Overview screen: four stat cards, and the dock schedule of the day.
<template>
  <div class="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
    {{#each STATS as |stat|}}
      <Card as |c|>
        <c.Header>
          <c.Description>{{stat.label}}</c.Description>
          <c.Title class="text-2xl font-semibold tabular-nums">{{stat.value}}</c.Title>
          <c.Action>
            <Badge @variant="outline">{{stat.change}}</Badge>
          </c.Action>
        </c.Header>
        <c.Footer class="text-sm text-muted-foreground">{{stat.note}}</c.Footer>
      </Card>
    {{/each}}
  </div>
  <h2 class="mt-8 mb-3 text-base font-semibold">Dock schedule</h2>
  <ul class="m-0 flex list-none flex-col gap-2 p-0 text-sm">
    {{#each DOCKS as |slot|}}
      <li
        class="flex flex-wrap items-center gap-x-4 gap-y-1 rounded-lg border px-4 py-3 border-border"
      >
        <span class="w-16 font-medium">{{slot.dock}}</span>
        <span class="flex-1">{{slot.carrier}}</span>
        <span class="text-muted-foreground">{{slot.load}}</span>
        <span class="tabular-nums">{{slot.window}}</span>
      </li>
    {{/each}}
  </ul>
</template>
