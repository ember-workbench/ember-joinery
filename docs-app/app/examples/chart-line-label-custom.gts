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

// The labels: the series declare them, and the label list shows them.
const labels = {
  visitors: 'Visitors',
  chrome: 'Chrome',
  safari: 'Safari',
  firefox: 'Firefox',
  edge: 'Edge',
  other: 'Other',
}

const margin = { top: 24, left: 24, right: 24 }
const dot = { fill: 'var(--color-visitors)' }
const activeDot = { r: 6 }
const browserLabel = (value: string) => labels[value as keyof typeof labels]

<template>
  <Card as |card|>
    <card.Header>
      <card.Title>Line Chart - Custom Label</card.Title>
      <card.Description>January - June 2024</card.Description>
    </card.Header>
    <card.Content>
      <ChartContainer as |chart|>
        <chart.Series @key="visitors" @label={{labels.visitors}} @color="var(--chart-2)" />
        <chart.Series @key="chrome" @label={{labels.chrome}} @color="var(--chart-1)" />
        <chart.Series @key="safari" @label={{labels.safari}} @color="var(--chart-2)" />
        <chart.Series @key="firefox" @label={{labels.firefox}} @color="var(--chart-3)" />
        <chart.Series @key="edge" @label={{labels.edge}} @color="var(--chart-4)" />
        <chart.Series @key="other" @label={{labels.other}} @color="var(--chart-5)" />
        <chart.LineChart @accessibilityLayer={{true}} @data={{chartData}} @margin={{margin}} as |c|>
          <c.CartesianGrid @vertical={{false}} />
          <c.ChartTooltip
            @cursor={{false}}
            @content={{component
              ChartTooltipContent
              indicator="line"
              nameKey="visitors"
              hideLabel=true
            }}
          />
          <c.Line
            @dataKey="visitors"
            @type="natural"
            @stroke="var(--color-visitors)"
            @strokeWidth={{2}}
            @dot={{dot}}
            @activeDot={{activeDot}}
            as |line|
          >
            <line.LabelList
              @position="top"
              @offset={{12}}
              @class="fill-foreground"
              @fontSize={{12}}
              @dataKey="browser"
              @formatter={{browserLabel}}
            />
          </c.Line>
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
