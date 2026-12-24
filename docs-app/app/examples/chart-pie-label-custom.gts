import type { TOC } from '@ember/component/template-only'
import { Card, Icon } from '@ember-joinery/ember'
import { ChartContainer, ChartTooltipContent, type PieLabelSignature } from '@ember-joinery/chart'
import { TrendingUp } from 'lucide'

const chartData = [
  { browser: 'chrome', visitors: 275, fill: 'var(--color-chrome)' },
  { browser: 'safari', visitors: 200, fill: 'var(--color-safari)' },
  { browser: 'firefox', visitors: 187, fill: 'var(--color-firefox)' },
  { browser: 'edge', visitors: 173, fill: 'var(--color-edge)' },
  { browser: 'other', visitors: 90, fill: 'var(--color-other)' },
]

// Each sector's label: its row's visitors (upstream's `label` function).
const VisitorsLabel: TOC<PieLabelSignature> = <template>
  <text
    cx={{@props.cx}}
    cy={{@props.cy}}
    x={{@props.x}}
    y={{@props.y}}
    text-anchor={{@props.textAnchor}}
    dominant-baseline={{@props.dominantBaseline}}
    fill="var(--foreground)"
  >{{@props.payload.visitors}}</text>
</template>

<template>
  <Card class="flex flex-col" as |card|>
    <card.Header class="items-center pb-0">
      <card.Title>Pie Chart - Custom Label</card.Title>
      <card.Description>January - June 2024</card.Description>
    </card.Header>
    <card.Content class="flex-1 pb-0">
      <ChartContainer class="mx-auto aspect-square max-h-[250px] px-0" as |chart|>
        <chart.Series @key="visitors" @label="Visitors" />
        <chart.Series @key="chrome" @label="Chrome" @color="var(--chart-1)" />
        <chart.Series @key="safari" @label="Safari" @color="var(--chart-2)" />
        <chart.Series @key="firefox" @label="Firefox" @color="var(--chart-3)" />
        <chart.Series @key="edge" @label="Edge" @color="var(--chart-4)" />
        <chart.Series @key="other" @label="Other" @color="var(--chart-5)" />
        <chart.PieChart as |c|>
          <c.ChartTooltip
            @content={{component ChartTooltipContent nameKey="visitors" hideLabel=true}}
          />
          <c.Pie
            @data={{chartData}}
            @dataKey="visitors"
            @labelLine={{false}}
            @label={{VisitorsLabel}}
            @nameKey="browser"
          />
        </chart.PieChart>
      </ChartContainer>
    </card.Content>
    <card.Footer class="flex-col gap-2 text-sm">
      <div class="flex items-center gap-2 leading-none font-medium">
        Trending up by 5.2% this month
        <Icon @icon={{TrendingUp}} class="h-4 w-4" />
      </div>
      <div class="leading-none text-muted-foreground">
        Showing total visitors for the last 6 months
      </div>
    </card.Footer>
  </Card>
</template>
