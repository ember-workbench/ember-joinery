import type { TOC } from '@ember/component/template-only'
import { Card, Icon } from '@ember-joinery/ember'
import {
  ChartContainer,
  ChartTooltipContent,
  Sector,
  type PieShapeSignature,
} from '@ember-joinery/chart'
import { TrendingUp } from 'lucide'

const chartData = [
  { browser: 'chrome', visitors: 275, fill: 'var(--color-chrome)' },
  { browser: 'safari', visitors: 200, fill: 'var(--color-safari)' },
  { browser: 'firefox', visitors: 187, fill: 'var(--color-firefox)' },
  { browser: 'edge', visitors: 173, fill: 'var(--color-edge)' },
  { browser: 'other', visitors: 90, fill: 'var(--color-other)' },
]

const ACTIVE_INDEX = 0

const outerRadiusOf = (index: number, outerRadius = 0) =>
  index === ACTIVE_INDEX ? outerRadius + 10 : outerRadius

// Each sector, the active one 10px further out (upstream's `shape` function). Glimmer has no
// spread, so the sector's props go to Sector as `@props`, as upstream spreads `{...props}`.
const SectorShape: TOC<PieShapeSignature> = <template>
  <Sector @props={{@props}} @outerRadius={{outerRadiusOf @index @props.outerRadius}} />
</template>

<template>
  <Card class="flex flex-col" as |card|>
    <card.Header class="items-center pb-0">
      <card.Title>Pie Chart - Donut Active</card.Title>
      <card.Description>January - June 2024</card.Description>
    </card.Header>
    <card.Content class="flex-1 pb-0">
      <ChartContainer class="mx-auto aspect-square max-h-[250px]" as |chart|>
        <chart.Series @key="visitors" @label="Visitors" />
        <chart.Series @key="chrome" @label="Chrome" @color="var(--chart-1)" />
        <chart.Series @key="safari" @label="Safari" @color="var(--chart-2)" />
        <chart.Series @key="firefox" @label="Firefox" @color="var(--chart-3)" />
        <chart.Series @key="edge" @label="Edge" @color="var(--chart-4)" />
        <chart.Series @key="other" @label="Other" @color="var(--chart-5)" />
        <chart.PieChart as |c|>
          <c.ChartTooltip
            @cursor={{false}}
            @content={{component ChartTooltipContent hideLabel=true}}
          />
          <c.Pie
            @data={{chartData}}
            @dataKey="visitors"
            @nameKey="browser"
            @innerRadius={{60}}
            @strokeWidth={{5}}
            @shape={{SectorShape}}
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
