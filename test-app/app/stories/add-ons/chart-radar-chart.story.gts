import { ChartContainer, ChartLegendContent, ChartTooltipContent } from '@ember-joinery/chart'
import { createStoryProps } from '@jig-ts/ember'
import { monthly } from './chart-data.ts'

export const story = {
  name: 'Joinery Add-ons/Chart/Radar Chart',
  props: createStoryProps({
    gridType: {
      type: 'select',
      label: 'Grid type',
      defaultValue: 'polygon',
      options: ['polygon', 'circle'],
    },
    fillOpacity: {
      type: 'number',
      label: 'Fill opacity',
      defaultValue: 0.6,
      min: 0,
      max: 1,
      step: 0.1,
    },
    dots: { type: 'boolean', label: 'Dots', defaultValue: false },
    mobile: { type: 'boolean', label: 'Show mobile', defaultValue: true },
    legend: { type: 'boolean', label: 'Legend', defaultValue: true },
  }),
}

export const template = <template>
  <ChartContainer style="height: 320px; aspect-ratio: 1; margin: 0 auto;" as |chart|>
    <chart.Series @key="desktop" @label="Desktop" @color="var(--chart-1)" />
    <chart.Series @key="mobile" @label="Mobile" @color="var(--chart-2)" />
    <chart.RadarChart @title="Visitors by month" @data={{monthly}} as |c|>
      <c.ChartTooltip
        @cursor={{false}}
        @content={{component ChartTooltipContent indicator="line"}}
      />
      <c.PolarAngleAxis @dataKey="month" />
      <c.PolarGrid @gridType={{story.props.gridType}} />
      <c.Radar
        @dataKey="desktop"
        @fill="var(--color-desktop)"
        @fillOpacity={{story.props.fillOpacity}}
        @dot={{story.props.dots}}
      />
      {{#if story.props.mobile}}
        <c.Radar @dataKey="mobile" @fill="var(--color-mobile)" @dot={{story.props.dots}} />
      {{/if}}
      {{#if story.props.legend}}
        <c.ChartLegend @content={{component ChartLegendContent}} />
      {{/if}}
    </chart.RadarChart>
  </ChartContainer>
</template>
