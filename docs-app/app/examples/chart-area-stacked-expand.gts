import { Card, Icon } from '@ember-joinery/ember'
import { ChartContainer, ChartTooltipContent } from '@ember-joinery/chart'
import { TrendingUp } from 'lucide'

const chartData = [
  { month: 'January', desktop: 186, mobile: 80, other: 45 },
  { month: 'February', desktop: 305, mobile: 200, other: 100 },
  { month: 'March', desktop: 237, mobile: 120, other: 150 },
  { month: 'April', desktop: 73, mobile: 190, other: 50 },
  { month: 'May', desktop: 209, mobile: 130, other: 100 },
  { month: 'June', desktop: 214, mobile: 140, other: 160 },
]

const margin = { left: 12, right: 12, top: 12 }
const monthAbbr = (value: string) => value.slice(0, 3)

<template>
  <Card as |card|>
    <card.Header>
      <card.Title>Area Chart - Stacked Expanded</card.Title>
      <card.Description>
        Showing total visitors for the last 6months
      </card.Description>
    </card.Header>
    <card.Content>
      <ChartContainer as |chart|>
        <chart.Series @key="desktop" @label="Desktop" @color="var(--chart-1)" />
        <chart.Series @key="mobile" @label="Mobile" @color="var(--chart-2)" />
        <chart.Series @key="other" @label="Other" @color="var(--chart-3)" />
        <chart.AreaChart
          @accessibilityLayer={{true}}
          @data={{chartData}}
          @margin={{margin}}
          @stackOffset="expand"
          as |c|
        >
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
            @content={{component ChartTooltipContent indicator="line"}}
          />
          <c.Area
            @dataKey="other"
            @type="natural"
            @fill="var(--color-other)"
            @fillOpacity={{0.1}}
            @stroke="var(--color-other)"
            @stackId="a"
          />
          <c.Area
            @dataKey="mobile"
            @type="natural"
            @fill="var(--color-mobile)"
            @fillOpacity={{0.4}}
            @stroke="var(--color-mobile)"
            @stackId="a"
          />
          <c.Area
            @dataKey="desktop"
            @type="natural"
            @fill="var(--color-desktop)"
            @fillOpacity={{0.4}}
            @stroke="var(--color-desktop)"
            @stackId="a"
          />
        </chart.AreaChart>
      </ChartContainer>
    </card.Content>
    <card.Footer>
      <div class="flex w-full items-start gap-2 text-sm">
        <div class="grid gap-2">
          <div class="flex items-center gap-2 leading-none font-medium">
            Trending up by 5.2% this month
            <Icon @icon={{TrendingUp}} class="h-4 w-4" />
          </div>
          <div class="flex items-center gap-2 leading-none text-muted-foreground">
            January - June 2024
          </div>
        </div>
      </div>
    </card.Footer>
  </Card>
</template>
