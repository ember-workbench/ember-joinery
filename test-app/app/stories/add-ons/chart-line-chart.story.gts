import { ChartContainer, ChartLegendContent, ChartTooltipContent } from '@ember-joinery/chart'
import { createStoryProps } from '@jig-ts/ember'
import { monthAbbr, monthly } from './chart-data.ts'

const margin = { left: 12, right: 12 }

export const story = {
  name: 'Joinery Add-ons/Chart/Line Chart',
  props: createStoryProps({
    type: {
      type: 'select',
      label: 'Curve',
      defaultValue: 'monotone',
      options: ['natural', 'linear', 'monotone', 'step'],
    },
    strokeWidth: { type: 'number', label: 'Stroke width', defaultValue: 2, min: 1, max: 8 },
    dots: { type: 'boolean', label: 'Dots', defaultValue: true },
    grid: { type: 'boolean', label: 'Grid', defaultValue: true },
    legend: { type: 'boolean', label: 'Legend', defaultValue: true },
  }),
}

export const template = <template>
  <ChartContainer style="height: 300px; max-width: 40rem;" as |chart|>
    <chart.Series @key="desktop" @label="Desktop" @color="var(--chart-1)" />
    <chart.Series @key="mobile" @label="Mobile" @color="var(--chart-2)" />
    <chart.LineChart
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
      <c.ChartTooltip @cursor={{false}} @content={{component ChartTooltipContent}} />
      <c.Line
        @dataKey="desktop"
        @type={{story.props.type}}
        @stroke="var(--color-desktop)"
        @strokeWidth={{story.props.strokeWidth}}
        @dot={{story.props.dots}}
      />
      <c.Line
        @dataKey="mobile"
        @type={{story.props.type}}
        @stroke="var(--color-mobile)"
        @strokeWidth={{story.props.strokeWidth}}
        @dot={{story.props.dots}}
      />
      {{#if story.props.legend}}
        <c.ChartLegend @content={{component ChartLegendContent}} />
      {{/if}}
    </chart.LineChart>
  </ChartContainer>
</template>
