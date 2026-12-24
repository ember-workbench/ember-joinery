import { ChartContainer, ChartLegendContent, ChartTooltipContent } from '@ember-joinery/chart'
import { createStoryProps } from '@jig-ts/ember'
import { monthAbbr, monthly } from './chart-data.ts'

const stackFor = (stacked: boolean) => (stacked ? 'a' : undefined)

export const story = {
  name: 'Joinery Add-ons/Chart/Bar Chart',
  props: createStoryProps({
    radius: { type: 'number', label: 'Radius', defaultValue: 4, min: 0, max: 16 },
    stacked: { type: 'boolean', label: 'Stacked', defaultValue: false },
    grid: { type: 'boolean', label: 'Grid', defaultValue: true },
    legend: { type: 'boolean', label: 'Legend', defaultValue: true },
  }),
}

export const template = <template>
  <ChartContainer style="height: 300px; max-width: 40rem;" as |chart|>
    <chart.Series @key="desktop" @label="Desktop" @color="var(--chart-1)" />
    <chart.Series @key="mobile" @label="Mobile" @color="var(--chart-2)" />
    <chart.BarChart
      @accessibilityLayer={{true}}
      @title="Visitors by month"
      @data={{monthly}}
      as |c|
    >
      {{#if story.props.grid}}
        <c.CartesianGrid @vertical={{false}} />
      {{/if}}
      <c.XAxis
        @dataKey="month"
        @tickLine={{false}}
        @tickMargin={{10}}
        @axisLine={{false}}
        @tickFormatter={{monthAbbr}}
      />
      <c.ChartTooltip
        @cursor={{false}}
        @content={{component ChartTooltipContent indicator="dashed"}}
      />
      <c.Bar
        @dataKey="desktop"
        @fill="var(--color-desktop)"
        @radius={{story.props.radius}}
        @stackId={{stackFor story.props.stacked}}
      />
      <c.Bar
        @dataKey="mobile"
        @fill="var(--color-mobile)"
        @radius={{story.props.radius}}
        @stackId={{stackFor story.props.stacked}}
      />
      {{#if story.props.legend}}
        <c.ChartLegend @content={{component ChartLegendContent}} />
      {{/if}}
    </chart.BarChart>
  </ChartContainer>
</template>
