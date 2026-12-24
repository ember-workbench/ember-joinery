import { htmlSafe } from '@ember/template'
import { ChartContainer, ChartLegendContent } from '@ember-joinery/chart'
import { createStoryProps } from '@jig-ts/ember'
import { monthAbbr, monthly } from './chart-data.ts'

const colors = [
  'var(--chart-1)',
  'var(--chart-2)',
  'var(--chart-3)',
  'var(--chart-4)',
  'var(--chart-5)',
]

const sized = (height: number) => htmlSafe(`height: ${height}px; max-width: 40rem;`)

export const story = {
  name: 'Joinery Add-ons/Chart/Chart Container',
  props: createStoryProps({
    desktopColor: {
      type: 'select',
      label: 'Desktop color',
      defaultValue: 'var(--chart-1)',
      options: colors,
    },
    mobileColor: {
      type: 'select',
      label: 'Mobile color',
      defaultValue: 'var(--chart-2)',
      options: colors,
    },
    height: { type: 'number', label: 'Height (px)', defaultValue: 260, min: 120, max: 500 },
  }),
}

export const template = <template>
  <ChartContainer @name="visitors" style={{sized story.props.height}} as |chart|>
    <chart.Series @key="desktop" @label="Desktop" @color={{story.props.desktopColor}} />
    <chart.Series @key="mobile" @label="Mobile" @color={{story.props.mobileColor}} />
    <chart.BarChart
      @accessibilityLayer={{true}}
      @title="Visitors by month"
      @data={{monthly}}
      as |c|
    >
      <c.CartesianGrid @vertical={{false}} />
      <c.XAxis
        @dataKey="month"
        @tickLine={{false}}
        @axisLine={{false}}
        @tickFormatter={{monthAbbr}}
      />
      <c.Bar @dataKey="desktop" @fill="var(--color-desktop)" @radius={{4}} />
      <c.Bar @dataKey="mobile" @fill="var(--color-mobile)" @radius={{4}} />
      <c.ChartLegend @content={{component ChartLegendContent}} />
    </chart.BarChart>
  </ChartContainer>
</template>
