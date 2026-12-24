import { Card } from '@ember-joinery/ember'
import { ChartContainer, ChartTooltipContent } from '@ember-joinery/chart'

const chartData = [
  { date: '2024-07-15', running: 450, swimming: 300 },
  { date: '2024-07-16', running: 380, swimming: 420 },
  { date: '2024-07-17', running: 520, swimming: 120 },
  { date: '2024-07-18', running: 140, swimming: 550 },
  { date: '2024-07-19', running: 600, swimming: 350 },
  { date: '2024-07-20', running: 480, swimming: 400 },
]

const weekday = (value: string) =>
  new Date(value).toLocaleDateString('en-US', {
    weekday: 'short',
  })
const bottom = [0, 0, 4, 4]
const top = [4, 4, 0, 0]

const longDate = (value: unknown) =>
  new Date(value as string).toLocaleDateString('en-US', {
    day: 'numeric',
    month: 'long',
    year: 'numeric',
  })

<template>
  <Card as |card|>
    <card.Header>
      <card.Title>Tooltip - Label Formatter</card.Title>
      <card.Description>Tooltip with label formatter.</card.Description>
    </card.Header>
    <card.Content>
      <ChartContainer as |chart|>
        <chart.Series @key="running" @label="Running" @color="var(--chart-1)" />
        <chart.Series @key="swimming" @label="Swimming" @color="var(--chart-2)" />
        <chart.BarChart @accessibilityLayer={{true}} @data={{chartData}} as |c|>
          <c.XAxis
            @dataKey="date"
            @tickLine={{false}}
            @tickMargin={{10}}
            @axisLine={{false}}
            @tickFormatter={{weekday}}
          />
          <c.Bar @dataKey="running" @stackId="a" @fill="var(--color-running)" @radius={{bottom}} />
          <c.Bar @dataKey="swimming" @stackId="a" @fill="var(--color-swimming)" @radius={{top}} />
          <c.ChartTooltip
            @content={{component ChartTooltipContent labelFormatter=longDate}}
            @cursor={{false}}
            @defaultIndex={{1}}
          />
        </chart.BarChart>
      </ChartContainer>
    </card.Content>
  </Card>
</template>
