import { Card, Icon } from '@ember-joinery/ember'
import { ChartContainer, ChartTooltipContent } from '@ember-joinery/chart'
import { TrendingUp } from 'lucide'

const chartData = [
  { browser: 'chrome', visitors: 275, fill: 'var(--color-chrome)' },
  { browser: 'safari', visitors: 200, fill: 'var(--color-safari)' },
  { browser: 'firefox', visitors: 187, fill: 'var(--color-firefox)' },
  { browser: 'edge', visitors: 173, fill: 'var(--color-edge)' },
  { browser: 'other', visitors: 90, fill: 'var(--color-other)' },
]

// The labels: the series declare them, and the ticks of the y-axis show them.
const labels = {
  visitors: 'Visitors',
  chrome: 'Chrome',
  safari: 'Safari',
  firefox: 'Firefox',
  edge: 'Edge',
  other: 'Other',
}

const margin = { left: 0 }
const browserLabel = (value: string) => labels[value as keyof typeof labels]

<template>
  <Card as |card|>
    <card.Header>
      <card.Title>Bar Chart - Mixed</card.Title>
      <card.Description>January - June 2024</card.Description>
    </card.Header>
    <card.Content>
      <ChartContainer as |chart|>
        <chart.Series @key="visitors" @label={{labels.visitors}} />
        <chart.Series @key="chrome" @label={{labels.chrome}} @color="var(--chart-1)" />
        <chart.Series @key="safari" @label={{labels.safari}} @color="var(--chart-2)" />
        <chart.Series @key="firefox" @label={{labels.firefox}} @color="var(--chart-3)" />
        <chart.Series @key="edge" @label={{labels.edge}} @color="var(--chart-4)" />
        <chart.Series @key="other" @label={{labels.other}} @color="var(--chart-5)" />
        <chart.BarChart
          @accessibilityLayer={{true}}
          @data={{chartData}}
          @layout="vertical"
          @margin={{margin}}
          as |c|
        >
          <c.YAxis
            @dataKey="browser"
            @type="category"
            @tickLine={{false}}
            @tickMargin={{10}}
            @axisLine={{false}}
            @tickFormatter={{browserLabel}}
          />
          <c.XAxis @dataKey="visitors" @type="number" @hide={{true}} />
          <c.ChartTooltip
            @cursor={{false}}
            @content={{component ChartTooltipContent hideLabel=true}}
          />
          <c.Bar @dataKey="visitors" @radius={{5}} />
        </chart.BarChart>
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
