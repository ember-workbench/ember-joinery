import { htmlSafe } from '@ember/template'
import { Card } from '@ember-joinery/ember'
import { CHANNELS } from './data.ts'

const width = (share: number) => htmlSafe(`width: ${share}%`)

// The Analytics tab: where the visitors come from. Each row has its number as text, so the
// bars are decoration.
<template>
  <Card as |c|>
    <c.Header>
      <c.Title>Traffic by channel</c.Title>
      <c.Description>The share of visitors from each source</c.Description>
    </c.Header>
    <c.Content>
      <ul class="m-0 flex list-none flex-col gap-4 p-0 text-sm">
        {{#each CHANNELS as |channel|}}
          <li>
            <div class="flex justify-between">
              <span>{{channel.name}}</span>
              <span class="tabular-nums">{{channel.share}}%</span>
            </div>
            <div class="mt-1 h-2 rounded-full bg-muted" aria-hidden="true">
              <div class="h-full rounded-full bg-primary" style={{width channel.share}}></div>
            </div>
          </li>
        {{/each}}
      </ul>
    </c.Content>
  </Card>
</template>
