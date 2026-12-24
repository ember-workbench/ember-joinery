import { ChartContainer, ChartLegendContent, ChartTooltipContent } from '@ember-joinery/chart'
import { createStoryProps } from '@jig-ts/ember'
import { monthAbbr, monthly } from './chart-data.ts'

const margin = { left: 12, right: 12 }
const stackFor = (stacked: boolean) => (stacked ? 'a' : undefined)

export const story = {
  name: 'Joinery Add-ons/Chart/Area Chart',
  props: createStoryProps({
    type: {
      type: 'select',
      label: 'Curve',
      defaultValue: 'natural',
      options: ['natural', 'linear', 'monotone', 'step'],
    },
    stacked: { type: 'boolean', label: 'Stacked', defaultValue: true },
    fillOpacity: {
      type: 'number',
      label: 'Fill opacity',
      defaultValue: 0.4,
      min: 0,
      max: 1,
      step: 0.1,
    },
    grid: { type: 'boolean', label: 'Grid', defaultValue: true },
    legend: { type: 'boolean', label: 'Legend', defaultValue: true },
  }),
}

export const template = <template>
  <ChartContainer style="height: 300px; max-width: 40rem;" as |chart|>
    <chart.Series @key="desktop" @label="Desktop" @color="var(--chart-1)" />
    <chart.Series @key="mobile" @label="Mobile" @color="var(--chart-2)" />
    <chart.AreaChart
      @accessibilityLayer={{true}}
      @title="Visitors by month"
      @data={{monthly}}
      @margin={{margin}}
      as |c|
    >
      {{#if story.props.grid}}
        <c.CartesianGrid @vertical={{false}} />
      {{/if}}
      <c.XAxis
        @dataKey="month"
        @tickLine={{false}}
        @axisLine={{false}}
        @tickMargin={{8}}
        @tickFormatter={{monthAbbr}}
      />
      <c.ChartTooltip
        @cursor={{false}}
        @content={{component ChartTooltipContent indicator="dot"}}
      />
      <c.Area
        @dataKey="mobile"
        @type={{story.props.type}}
        @fill="var(--color-mobile)"
        @fillOpacity={{story.props.fillOpacity}}
        @stroke="var(--color-mobile)"
        @stackId={{stackFor story.props.stacked}}
      />
      <c.Area
        @dataKey="desktop"
        @type={{story.props.type}}
        @fill="var(--color-desktop)"
        @fillOpacity={{story.props.fillOpacity}}
        @stroke="var(--color-desktop)"
        @stackId={{stackFor story.props.stacked}}
      />
      {{#if story.props.legend}}
        <c.ChartLegend @content={{component ChartLegendContent}} />
      {{/if}}
    </chart.AreaChart>
  </ChartContainer>
</template>
