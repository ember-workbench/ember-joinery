import { ChartContainer, ChartLegendContent, ChartTooltipContent } from '@ember-joinery/chart'
import { createStoryProps } from '@jig-ts/ember'
import { browsers } from './chart-data.ts'

export const story = {
  name: 'Joinery Add-ons/Chart/Pie Chart',
  props: createStoryProps({
    innerRadius: { type: 'number', label: 'Inner radius', defaultValue: 60, min: 0, max: 100 },
    paddingAngle: { type: 'number', label: 'Padding angle', defaultValue: 0, min: 0, max: 10 },
    cornerRadius: { type: 'number', label: 'Corner radius', defaultValue: 0, min: 0, max: 12 },
    labels: { type: 'boolean', label: 'Labels', defaultValue: false },
    legend: { type: 'boolean', label: 'Legend', defaultValue: true },
  }),
}

export const template = <template>
  <ChartContainer style="height: 320px; aspect-ratio: 1; margin: 0 auto;" as |chart|>
    <chart.Series @key="visitors" @label="Visitors" />
    <chart.Series @key="chrome" @label="Chrome" @color="var(--chart-1)" />
    <chart.Series @key="safari" @label="Safari" @color="var(--chart-2)" />
    <chart.Series @key="firefox" @label="Firefox" @color="var(--chart-3)" />
    <chart.Series @key="edge" @label="Edge" @color="var(--chart-4)" />
    <chart.Series @key="other" @label="Other" @color="var(--chart-5)" />
    <chart.PieChart @title="Visitors by browser" as |c|>
      <c.ChartTooltip @cursor={{false}} @content={{component ChartTooltipContent hideLabel=true}} />
      <c.Pie
        @data={{browsers}}
        @dataKey="visitors"
        @nameKey="browser"
        @innerRadius={{story.props.innerRadius}}
        @paddingAngle={{story.props.paddingAngle}}
        @cornerRadius={{story.props.cornerRadius}}
        @label={{story.props.labels}}
      />
      {{#if story.props.legend}}
        <c.ChartLegend @content={{component ChartLegendContent nameKey="browser"}} />
      {{/if}}
    </chart.PieChart>
  </ChartContainer>
</template>
