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

const browserLabel = (value: string) => labels[value as keyof typeof labels]

<template>
  <Card class="flex flex-col" as |card|>
    <card.Header class="items-center pb-0">
      <card.Title>Pie Chart - Label List</card.Title>
      <card.Description>January - June 2024</card.Description>
    </card.Header>
    <card.Content class="flex-1 pb-0">
      <ChartContainer
        class="mx-auto aspect-square max-h-[250px] [&_.recharts-text]:fill-background"
        as |chart|
      >
        <chart.Series @key="visitors" @label={{labels.visitors}} />
        <chart.Series @key="chrome" @label={{labels.chrome}} @color="var(--chart-1)" />
        <chart.Series @key="safari" @label={{labels.safari}} @color="var(--chart-2)" />
        <chart.Series @key="firefox" @label={{labels.firefox}} @color="var(--chart-3)" />
        <chart.Series @key="edge" @label={{labels.edge}} @color="var(--chart-4)" />
        <chart.Series @key="other" @label={{labels.other}} @color="var(--chart-5)" />
        <chart.PieChart as |c|>
          <c.ChartTooltip
            @content={{component ChartTooltipContent nameKey="visitors" hideLabel=true}}
          />
          <c.Pie @data={{chartData}} @dataKey="visitors" as |pie|>
            <pie.LabelList
              @dataKey="browser"
              @class="fill-background"
              @stroke="none"
              @fontSize={{12}}
              @formatter={{browserLabel}}
            />
          </c.Pie>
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
