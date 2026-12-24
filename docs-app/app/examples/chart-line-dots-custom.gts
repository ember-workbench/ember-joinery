import type { TOC } from '@ember/component/template-only'
import { Card, Icon } from '@ember-joinery/ember'
import { ChartContainer, ChartTooltipContent, type DotArgs } from '@ember-joinery/chart'
import { GitCommitVertical, TrendingUp } from 'lucide'

const chartData = [
  { month: 'January', desktop: 186, mobile: 80 },
  { month: 'February', desktop: 305, mobile: 200 },
  { month: 'March', desktop: 237, mobile: 120 },
  { month: 'April', desktop: 73, mobile: 190 },
  { month: 'May', desktop: 209, mobile: 130 },
  { month: 'June', desktop: 214, mobile: 140 },
]

const margin = { left: 12, right: 12 }
const monthAbbr = (value: string) => value.slice(0, 3)

const r = 24
const centred = (value: number) => value - r / 2

// Each point drawn as lucide's GitCommitVertical, 24px square and centred on the point
// (upstream's `dot` render function).
const CommitDot: TOC<{ Args: DotArgs; Element: Element }> = <template>
  <Icon
    @icon={{GitCommitVertical}}
    @size={{r}}
    x={{centred @cx}}
    y={{centred @cy}}
    fill="hsl(var(--background))"
    stroke="var(--color-desktop)"
  />
</template>

<template>
  <Card as |card|>
    <card.Header>
      <card.Title>Line Chart - Custom Dots</card.Title>
      <card.Description>January - June 2024</card.Description>
    </card.Header>
    <card.Content>
      <ChartContainer as |chart|>
        <chart.Series @key="desktop" @label="Desktop" @color="var(--chart-1)" />
        <chart.Series @key="mobile" @label="Mobile" @color="var(--chart-2)" />
        <chart.LineChart @accessibilityLayer={{true}} @data={{chartData}} @margin={{margin}} as |c|>
          <c.CartesianGrid @vertical={{false}} />
          <c.XAxis
            @dataKey="month"
            @tickLine={{false}}
            @axisLine={{false}}
            @tickMargin={{8}}
            @tickFormatter={{monthAbbr}}
          />
          <c.ChartTooltip
            @cursor={{false}}
            @content={{component ChartTooltipContent hideLabel=true}}
          />
          <c.Line
            @dataKey="desktop"
            @type="natural"
            @stroke="var(--color-desktop)"
            @strokeWidth={{2}}
            @dot={{CommitDot}}
          />
        </chart.LineChart>
      </ChartContainer>
    </card.Content>
    <card.Footer class="flex-col items-start gap-2 text-sm">
      <div class="flex gap-2 leading-none font-medium">
        Trending up by 5.2% this month
        <Icon @icon={{TrendingUp}} class="h-4 w-4" />
      </div>
      <div class="leading-none text-muted-foreground">
        Showing total visitors for the last 6 months
      </div>
    </card.Footer>
  </Card>
</template>
