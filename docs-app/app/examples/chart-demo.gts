import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Card } from '@ember-joinery/ember'
import { ChartContainer, ChartTooltipContent } from '@ember-joinery/chart'

const chartData = [
  { date: '2024-04-01', desktop: 222, mobile: 150 },
  { date: '2024-04-02', desktop: 97, mobile: 180 },
  { date: '2024-04-03', desktop: 167, mobile: 120 },
  { date: '2024-04-04', desktop: 242, mobile: 260 },
  { date: '2024-04-05', desktop: 373, mobile: 290 },
  { date: '2024-04-06', desktop: 301, mobile: 340 },
  { date: '2024-04-07', desktop: 245, mobile: 180 },
  { date: '2024-04-08', desktop: 409, mobile: 320 },
  { date: '2024-04-09', desktop: 59, mobile: 110 },
  { date: '2024-04-10', desktop: 261, mobile: 190 },
  { date: '2024-04-11', desktop: 327, mobile: 350 },
  { date: '2024-04-12', desktop: 292, mobile: 210 },
  { date: '2024-04-13', desktop: 342, mobile: 380 },
  { date: '2024-04-14', desktop: 137, mobile: 220 },
  { date: '2024-04-15', desktop: 120, mobile: 170 },
  { date: '2024-04-16', desktop: 138, mobile: 190 },
  { date: '2024-04-17', desktop: 446, mobile: 360 },
  { date: '2024-04-18', desktop: 364, mobile: 410 },
  { date: '2024-04-19', desktop: 243, mobile: 180 },
  { date: '2024-04-20', desktop: 89, mobile: 150 },
  { date: '2024-04-21', desktop: 137, mobile: 200 },
  { date: '2024-04-22', desktop: 224, mobile: 170 },
  { date: '2024-04-23', desktop: 138, mobile: 230 },
  { date: '2024-04-24', desktop: 387, mobile: 290 },
  { date: '2024-04-25', desktop: 215, mobile: 250 },
  { date: '2024-04-26', desktop: 75, mobile: 130 },
  { date: '2024-04-27', desktop: 383, mobile: 420 },
  { date: '2024-04-28', desktop: 122, mobile: 180 },
  { date: '2024-04-29', desktop: 315, mobile: 240 },
  { date: '2024-04-30', desktop: 454, mobile: 380 },
]

// The labels: the series declare them, and the buttons show them.
const labels = {
  views: 'Page Views',
  desktop: 'Desktop',
  mobile: 'Mobile',
}

type ChartKey = 'desktop' | 'mobile'

const margin = { left: 12, right: 12 }
const shortDate = (value: string) =>
  new Date(value).toLocaleDateString('en-US', {
    month: 'short',
    day: 'numeric',
  })
const longDate = (value: unknown) =>
  new Date(String(value)).toLocaleDateString('en-US', {
    month: 'short',
    day: 'numeric',
    year: 'numeric',
  })

export default class ChartDemo extends Component {
  @tracked activeChart: ChartKey = 'desktop'

  readonly keys: ChartKey[] = ['desktop', 'mobile']

  readonly total = {
    desktop: chartData.reduce((acc, curr) => acc + curr.desktop, 0),
    mobile: chartData.reduce((acc, curr) => acc + curr.mobile, 0),
  }

  isActive = (key: ChartKey) => String(this.activeChart === key)
  labelOf = (key: ChartKey) => labels[key]
  totalOf = (key: ChartKey) => this.total[key].toLocaleString()
  colorOf = (key: ChartKey) => `var(--color-${key})`
  setActiveChart = (key: ChartKey) => (this.activeChart = key)

  <template>
    <Card class="py-0 pb-4" as |card|>
      <card.Header class="flex flex-col items-stretch border-b p-0! sm:flex-row">
        <div class="flex flex-1 flex-col justify-center gap-1 px-6 pt-4 pb-3 sm:py-0!">
          <card.Title>Bar Chart - Interactive</card.Title>
          <card.Description>
            Showing total visitors for the last 3 months
          </card.Description>
        </div>
        <div class="flex">
          {{#each this.keys as |key|}}
            <button
              type="button"
              data-active={{this.isActive key}}
              class="relative z-30 flex flex-1 flex-col justify-center gap-1 border-t px-6 py-4 text-left even:border-l data-[active=true]:bg-muted/50 sm:border-t-0 sm:border-l sm:px-8 sm:py-6"
              {{on "click" (fn this.setActiveChart key)}}
            >
              <span class="text-xs text-muted-foreground">
                {{this.labelOf key}}
              </span>
              <span class="text-lg leading-none font-bold sm:text-3xl">
                {{this.totalOf key}}
              </span>
            </button>
          {{/each}}
        </div>
      </card.Header>
      <card.Content class="px-2 sm:p-6">
        <ChartContainer class="aspect-auto h-[250px] w-full" as |chart|>
          <chart.Series @key="views" @label={{labels.views}} />
          <chart.Series @key="desktop" @label={{labels.desktop}} @color="var(--chart-2)" />
          <chart.Series @key="mobile" @label={{labels.mobile}} @color="var(--chart-1)" />
          <chart.BarChart
            @accessibilityLayer={{true}}
            @data={{chartData}}
            @margin={{margin}}
            as |c|
          >
            <c.CartesianGrid @vertical={{false}} />
            <c.XAxis
              @dataKey="date"
              @tickLine={{false}}
              @axisLine={{false}}
              @tickMargin={{8}}
              @minTickGap={{32}}
              @tickFormatter={{shortDate}}
            />
            <c.ChartTooltip
              @content={{component
                ChartTooltipContent
                class="w-[150px]"
                nameKey="views"
                labelFormatter=longDate
              }}
            />
            <c.Bar @dataKey={{this.activeChart}} @fill={{this.colorOf this.activeChart}} />
          </chart.BarChart>
        </ChartContainer>
      </card.Content>
    </Card>
  </template>
}
