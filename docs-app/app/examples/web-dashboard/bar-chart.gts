import { htmlSafe } from '@ember/template'
import { Card } from '@ember-joinery/ember'
import { WEEKS } from './data.ts'

const count = (value: number) => value.toLocaleString('en-US')
const most = Math.max(...WEEKS.map(week => week.visitors))
const first = WEEKS[0]!
const last = WEEKS[WEEKS.length - 1]!

// The text alternative of the chart: what a reader of the bars learns from them.
const SUMMARY = `Visitors by week, from week ${first.week} to week ${last.week}. They go up from ${count(first.visitors)} to ${count(last.visitors)}.`

const height = (visitors: number) => htmlSafe(`height: ${Math.round((visitors / most) * 100)}%`)

// A bar chart made of plain elements: one bar for each week. It is one image to assistive
// technology, and its label says what the bars show.
<template>
  <Card as |c|>
    <c.Header>
      <c.Title>Visitors by week</c.Title>
      <c.Description>The last 12 weeks</c.Description>
    </c.Header>
    <c.Content>
      <div role="img" aria-label={{SUMMARY}} class="flex h-48 items-end gap-1 sm:gap-2">
        {{#each WEEKS as |week|}}
          <div class="flex-1 rounded-t-sm bg-primary" style={{height week.visitors}}></div>
        {{/each}}
      </div>
      <div class="mt-2 flex justify-between text-xs text-muted-foreground" aria-hidden="true">
        <span>Week {{first.week}}</span>
        <span>Week {{last.week}}</span>
      </div>
    </c.Content>
  </Card>
</template>
