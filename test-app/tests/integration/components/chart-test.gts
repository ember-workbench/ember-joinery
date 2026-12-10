import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender, settled } from '@ember/test-helpers'
import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import type { TOC } from '@ember/component/template-only'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { TrendingDown, TrendingUp } from 'lucide'
import {
  ChartContainer,
  ChartLegendContent,
  ChartStyle,
  ChartTooltipContent,
  Dot,
  type ChartConfig,
  type DotArgs,
  type TooltipFormatterSignature,
} from '@ember-joinery/chart'
import { ChartTooltipHarness } from '@ember-joinery/chart/test-support'
import { the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { Chart } from 'test-app/tests/helpers/harnesses/components/chart'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

/** The tooltip rendered on its own inside the test's element with `data-test-<id>`. */
const tooltipIn = (id: string) => new ChartTooltipHarness({ within: fixture(id).element })

// The data and config of shadcn's chart examples.
const chartData = [
  { month: 'January', desktop: 186, mobile: 80 },
  { month: 'February', desktop: 305, mobile: 200 },
  { month: 'March', desktop: 237, mobile: 120 },
  { month: 'April', desktop: 73, mobile: 190 },
  { month: 'May', desktop: 209, mobile: 130 },
  { month: 'June', desktop: 214, mobile: 140 },
]

const chartConfig = {
  desktop: { label: 'Desktop', color: 'var(--chart-1)' },
  mobile: { label: 'Mobile', color: 'var(--chart-2)' },
} satisfies ChartConfig

const monthAbbr = (value: string) => value.slice(0, 3)
const twelve = { left: 12, right: 12 }

// What recharts 3.8 draws for the same charts at the same size (dumped from the parity app), so
// these tests hold Joinery's geometry to recharts'.
const RECHARTS = {
  areaDefault: {
    area: 'M12,41.456C25.667,25.385,39.333,9.313,53,4.641C66.667,-0.032,80.333,6.696,94,25.678C107.667,44.661,121.333,75.898,135,76.416C148.667,76.933,162.333,46.731,176,34.341C189.667,21.95,203.333,27.372,217,32.794L217,99C203.333,99,189.667,99,176,99C162.333,99,148.667,99,135,99C121.333,99,107.667,99,94,99C80.333,99,66.667,99,53,99C39.333,99,25.667,99,12,99Z',
    curve:
      'M12,41.456C25.667,25.385,39.333,9.313,53,4.641C66.667,-0.032,80.333,6.696,94,25.678C107.667,44.661,121.333,75.898,135,76.416C148.667,76.933,162.333,46.731,176,34.341C189.667,21.95,203.333,27.372,217,32.794',
  },
  areaAxes: {
    mobile:
      'M40,85.8C51.8,75.505,63.6,65.211,75.4,66C87.2,66.789,99,78.663,110.8,79.2C122.6,79.737,134.4,68.937,146.2,67.65C158,66.363,169.8,74.589,181.6,77.55C193.4,80.511,205.2,78.205,217,75.9L217,99C205.2,99,193.4,99,181.6,99C169.8,99,158,99,146.2,99C134.4,99,122.6,99,110.8,99C99,99,87.2,99,75.4,99C63.6,99,51.8,99,40,99Z',
    desktop:
      'M40,55.11C51.8,36.244,63.6,17.377,75.4,15.675C87.2,13.973,99,29.434,110.8,40.095C122.6,50.756,134.4,56.616,146.2,55.605C158,54.594,169.8,46.713,181.6,43.065C193.4,39.417,205.2,40.004,217,40.59L217,75.9C205.2,78.205,193.4,80.511,181.6,77.55C169.8,74.589,158,66.363,146.2,67.65C134.4,68.937,122.6,79.737,110.8,79.2C99,78.663,87.2,66.789,75.4,66C63.6,65.211,51.8,75.505,40,85.8Z',
  },
  lineDots: {
    curve:
      'M12,52.344C28.733,32.051,45.467,11.759,62.2,5.859C78.933,-0.04,95.667,8.454,112.4,32.422C129.133,56.39,145.867,95.831,162.6,96.484C179.333,97.138,196.067,59.004,212.8,43.359C229.533,27.715,246.267,34.561,263,41.406',
  },
}

module('Integration | components | chart', function (hooks) {
  setupRenderingTest(hooks)

  test('ChartContainer renders upstream classes, data attributes and colour variables', async function () {
    const config = {
      desktop: { label: 'Desktop', color: '#2563eb' },
      mobile: { label: 'Mobile', theme: { light: '#60a5fa', dark: '#dc2626' } },
      views: { label: 'Page Views' },
    } satisfies ChartConfig
    await render(
      <template>
        <ChartContainer
          @config={{config}}
          @id="visitors"
          @name="visitors"
          class="h-[200px]"
          as |chart|
        >
          <chart.BarChart @data={{chartData}} as |c|>
            <c.Bar @dataKey="desktop" @fill="var(--color-desktop)" />
          </chart.BarChart>
        </ChartContainer>
      </template>,
    )
    const chart = new Chart('visitors')
    await chart.classesOf('element').should.include('jn-chart')
    await chart.attributeOf('element', 'data-slot').should.equal('chart')
    await chart.attributeOf('element', 'data-chart').should.equal('chart-visitors')
    await chart.attributeOf('element', 'data-test-jn').should.equal('chart')
    // a config colour
    await chart.read('color', 'desktop').should.equal('#2563eb')
    // a theme's light colour
    await chart.read('color', 'mobile').should.equal('#60a5fa')
    // nothing for an entry without a colour
    await chart.read('color', 'views').should.equal('')
    // a rule for dark mode
    await chart.read('styleText').should.include('.dark [data-chart=chart-visitors]')
    // the theme's dark colour
    await chart.read('styleText').should.include('--color-mobile: #dc2626;')
    // upstream's inline utilities
    await chart.styleOf('element', 'display').should.equal('flex')
    // text-xs
    await chart.styleOf('element', 'font-size').should.equal('12px')
    await a11yAudit()
  })

  test('an area chart draws the same area and line recharts draws', async function () {
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} @name="area" style="width: 229px" as |chart|>
          <chart.AreaChart
            @data={{chartData}}
            @margin={{twelve}}
            @accessibilityLayer={{true}}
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
            <c.Area
              @dataKey="desktop"
              @type="natural"
              @fill="var(--color-desktop)"
              @fillOpacity={{0.4}}
              @stroke="var(--color-desktop)"
            />
          </chart.AreaChart>
        </ChartContainer>
      </template>,
    )
    const chart = new Chart('area')
    await chart.read('width').should.equal(229)
    // aspect-video: 229 × 9 / 16, rounded
    await chart.read('height').should.equal(129)
    // margins and the x-axis
    await chart.read('plot').should.eql({ x: 12, y: 0, width: 205, height: 99 })
    const area = chart.seriesFor('desktop')
    await the(area.type).should.equal('area')
    await the(area.areaPath).should.equal(RECHARTS.areaDefault.area)
    await the(area.path).should.equal(RECHARTS.areaDefault.curve)
    await the(area.fill).should.equal('var(--color-desktop)')
    await chart.read('xTicks').should.eql(['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'])
    // no y-axis drawn
    await chart.read('yTicks').should.eql([])
    // the plot edges
    await the(
      chart.gridLines.horizontal.includes(99) && chart.gridLines.horizontal.includes(0),
    ).should.be.true()
    // vertical={false}
    await the(chart.gridLines.vertical).should.eql([])
    const tick = chart.tickLabel('xAxis')
    await chart.attributeOf(tick, 'x').should.equal('12')
    // below the plot by tickSize and tickMargin
    await chart.attributeOf(tick, 'y').should.equal('113')
    await chart.attributeOf(chart.tspanOf(tick), 'dy').should.equal('0.71em')
    // shadcn's CSS greys `.recharts-cartesian-axis-tick text`, recharts 2's labels; recharts 3
    // draws them in `.recharts-cartesian-axis-tick-label`, so they keep #666 on ui.shadcn.com too.
    await chart.attributeOf(tick, 'fill').should.equal('#666')
    await a11yAudit()
  })

  test('stacked areas stack, and a y-axis takes its tick count', async function () {
    const margin = { left: -20, right: 12 }
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} style="width: 229px" as |chart|>
          <chart.AreaChart @data={{chartData}} @margin={{margin}} as |c|>
            <c.CartesianGrid @vertical={{false}} />
            <c.XAxis
              @dataKey="month"
              @tickLine={{false}}
              @axisLine={{false}}
              @tickMargin={{8}}
              @tickFormatter={{monthAbbr}}
            />
            <c.YAxis @tickLine={{false}} @axisLine={{false}} @tickMargin={{8}} @tickCount={{3}} />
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
      </template>,
    )
    const chart = new Chart()
    // the y-axis takes 60px from the left margin
    await chart.read('plot').should.eql({ x: 40, y: 0, width: 177, height: 99 })
    // nice ticks over the stacked total
    await chart.read('yTicks').should.eql(['0', '300', '600'])
    await the(chart.seriesFor('mobile').areaPath).should.equal(RECHARTS.areaAxes.mobile)
    // on top of mobile
    await the(chart.seriesFor('desktop').areaPath).should.equal(RECHARTS.areaAxes.desktop)
    const label = chart.tickLabel('yAxis')
    await chart.attributeOf(label, 'x').should.equal('26')
    await chart.attributeOf(label, 'text-anchor').should.equal('end')
    await a11yAudit()
  })

  test('a line chart draws its line and dots as recharts does', async function () {
    const dot = { fill: 'var(--color-desktop)' }
    const activeDot = { r: 6 }
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} style="width: 275px" as |chart|>
          <chart.LineChart @data={{chartData}} @margin={{twelve}} as |c|>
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
              @content={{component ChartTooltipContent hideLabel=true}}
            />
            <c.Line
              @dataKey="desktop"
              @type="natural"
              @stroke="var(--color-desktop)"
              @strokeWidth={{2}}
              @dot={{dot}}
              @activeDot={{activeDot}}
            />
          </chart.LineChart>
        </ChartContainer>
      </template>,
    )
    const chart = new Chart()
    const line = chart.seriesFor('desktop')
    await the(line.type).should.equal('line')
    await the(line.path).should.equal(RECHARTS.lineDots.curve)
    await the(line.stroke).should.equal('var(--color-desktop)')
    const dots = chart.dots('desktop')
    await the(dots).should.have.length(6)
    await chart.attributeOf(dots[1]!, 'r').should.equal('3')
    await chart.attributeOf(dots[1]!, 'cx').should.equal('62.2')
    await chart.attributeOf(dots[1]!, 'cy').should.equal('5.859375')
    await chart.attributeOf(dots[1]!, 'fill').should.equal('var(--color-desktop)')
    await chart.attributeOf(dots[1]!, 'stroke-width').should.equal('2')
    await chart.classesOf(dots[1]!).should.include('recharts-line-dot')

    await chart.hover(1)
    await chart.read('isTooltipVisible').should.be.true()
    await chart.read('activeDots').should.have.length(1)
    // activeDot={{r: 6}}
    await chart.attributeOf(chart.activeDots[0]!, 'r').should.equal('6')
    await chart.attributeOf(chart.activeDots[0]!, 'stroke').should.equal('#fff')
    // cursor={false}
    await chart.read('cursor').should.be.null()
    // hideLabel
    await the(chart.tooltip?.label).should.be.null()
    await the(chart.tooltip?.names).should.eql(['Desktop'])
    await a11yAudit()
  })

  test('a bar chart lays out grouped bars, its legend, and a band cursor', async function () {
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} style="width: 1200px" as |chart|>
          <chart.BarChart @data={{chartData}} @accessibilityLayer={{true}} as |c|>
            <c.CartesianGrid @vertical={{false}} />
            <c.XAxis
              @dataKey="month"
              @tickLine={{false}}
              @tickMargin={{10}}
              @axisLine={{false}}
              @tickFormatter={{monthAbbr}}
            />
            <c.ChartTooltip @content={{component ChartTooltipContent}} />
            <c.ChartLegend @content={{component ChartLegendContent}} />
            <c.Bar @dataKey="desktop" @fill="var(--color-desktop)" @radius={{4}} />
            <c.Bar @dataKey="mobile" @fill="var(--color-mobile)" @radius={{4}} />
          </chart.BarChart>
        </ChartContainer>
      </template>,
    )
    const chart = new Chart()
    await chart.read('height').should.equal(675)
    await the(chart.legend?.labels).should.eql(['Desktop', 'Mobile'])
    // pt-3 and a 16px line
    await the(chart.legendWrapper.offsetHeight).should.equal(28)
    // the legend takes its height from the plot
    await chart.read('plot').should.eql({ x: 5, y: 5, width: 1190, height: 607 })
    const [january] = chart.bars('desktop')
    // recharts' bar: 10% of the band each side, a 4px gap, radius 4
    await the(january!.getAttribute('d')!.replace(/\s+/g, ' ')).should.equal(
      'M 24.8333,263.1813 A 4,4,0,0,1,28.8333,259.1813 L 97.8333,259.1813 A 4,4,0,0,1,101.8333,263.1813 L 101.8333,608 A 4,4,0,0,1,97.8333,612 L 28.8333,612 A 4,4,0,0,1,24.8333,608 Z',
    )
    await the(chart.seriesFor('mobile').points.map(point => point.x)).should.eql([
      105.833, 304.167, 502.5, 700.833, 899.167, 1097.5,
    ])
    // band centres
    await chart.read('categories').should.eql([104.167, 302.5, 500.833, 699.167, 897.5, 1095.833])

    await chart.hover(1)
    await chart.read('isTooltipVisible').should.be.true()
    await the(chart.tooltip?.label).should.equal('February')
    // sorted by name, as recharts sorts them
    await the(chart.tooltip?.names).should.eql(['Desktop', 'Mobile'])
    await the(chart.tooltip?.entryValues).should.eql(['305', '200'])
    await the(chart.tooltip?.indicator).should.equal('dot')
    await chart.classesOf('cursor').should.include('recharts-rectangle')
    await chart.classesOf('cursor').should.include('recharts-tooltip-cursor')
    // the band under the pointer, as recharts' cursor
    await the(chart.cursor!.getAttribute('d')!.replace(/\s+/g, ' ')).should.equal(
      'M 203.3333,5.5 h 198.3333 v 606 h -198.3333 Z',
    )
    await chart.unhover()
    await chart.read('isTooltipVisible').should.be.false()
    await a11yAudit()
  })

  test('the tooltip follows the pointer and stays inside the plot', async function () {
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} style="width: 229px" as |chart|>
          <chart.AreaChart @data={{chartData}} @margin={{twelve}} as |c|>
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
              @dataKey="desktop"
              @type="natural"
              @fill="var(--color-desktop)"
              @fillOpacity={{0.4}}
              @stroke="var(--color-desktop)"
            />
          </chart.AreaChart>
        </ChartContainer>
      </template>,
    )
    const chart = new Chart()
    await chart.hover(2)
    const tooltip = chart.tooltip!
    await tooltip.read('indicator').should.equal('line')
    // one series and a line: the label nests beside it
    await tooltip.read('label').should.equal('March')
    await the(tooltip.items.map(item => [item.name, item.value])).should.eql([['Desktop', '237']])
    // w-1
    await tooltip.styleOf(tooltip.items[0]!.indicator, 'width').should.equal('4px')
    const [dot] = chart.activeDots
    await chart.attributeOf(dot!, 'cx').should.equal('94')
    await chart.attributeOf(dot!, 'r').should.equal('4')
    await chart.attributeOf(dot!, 'fill').should.equal('var(--color-desktop)')
    const position = chart.tooltipPosition!
    const width = chart.tooltipWrapper.offsetWidth
    // inside the plot across
    await the(position.x >= 12 && position.x + width <= 217 + 1).should.be.true()
    // flipped to the left of the point
    await the(position.x).should.equal(Math.max(94 - width - 10, 12))
    await a11yAudit()
  })

  test('the keyboard moves the tooltip between rows (the accessibility layer)', async function () {
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} style="width: 400px" as |chart|>
          <chart.LineChart @data={{chartData}} @accessibilityLayer={{true}} as |c|>
            <c.XAxis @dataKey="month" />
            <c.ChartTooltip @content={{component ChartTooltipContent}} />
            <c.Line @dataKey="desktop" @stroke="var(--color-desktop)" />
            <c.Line @dataKey="mobile" @stroke="var(--color-mobile)" />
          </chart.LineChart>
        </ChartContainer>
      </template>,
    )
    const chart = new Chart()
    await chart.attributeOf('surface', 'role').should.equal('application')
    await chart.attributeOf('surface', 'tabindex').should.equal('0')
    await chart.read('isTooltipVisible').should.be.false()

    await chart.focus()
    // focus shows the first row
    await chart.read('isTooltipVisible').should.be.true()
    await the(chart.tooltip?.label).should.equal('January')
    await chart.press('ArrowRight')
    await the(chart.tooltip?.label).should.equal('February')
    await chart.press('ArrowLeft')
    await chart.press('ArrowLeft')
    // stops at the first row
    await the(chart.tooltip?.label).should.equal('January')
    await chart.press('Enter')
    // Enter hides it
    await chart.read('isTooltipVisible').should.be.false()
    await chart.press('Enter')
    // and shows it again
    await chart.read('isTooltipVisible').should.be.true()
    await chart.blur()
    // leaving the chart hides it
    await chart.read('isTooltipVisible').should.be.false()
    await a11yAudit()
  })

  test('without the accessibility layer the chart takes no focus', async function () {
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} style="width: 400px" as |chart|>
          <chart.LineChart @data={{chartData}} @accessibilityLayer={{false}} as |c|>
            <c.Line @dataKey="desktop" />
          </chart.LineChart>
        </ChartContainer>
      </template>,
    )
    const chart = new Chart()
    await chart.attributeOf('surface', 'role').should.be.null()
    await chart.attributeOf('surface', 'tabindex').should.be.null()
    await a11yAudit()
  })

  test('a reversed x-axis runs right to left, and the arrow keys follow it (RTL)', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <ChartContainer @config={{chartConfig}} style="width: 400px" as |chart|>
            <chart.BarChart @data={{chartData}} as |c|>
              <c.CartesianGrid @vertical={{false}} />
              <c.XAxis
                @dataKey="month"
                @tickLine={{false}}
                @axisLine={{false}}
                @tickFormatter={{monthAbbr}}
                @reversed={{true}}
              />
              <c.ChartTooltip @content={{component ChartTooltipContent}} />
              <c.ChartLegend @content={{component ChartLegendContent}} />
              <c.Bar @dataKey="desktop" @fill="var(--color-desktop)" @radius={{4}} />
            </chart.BarChart>
          </ChartContainer>
        </DirectionProvider>
      </template>,
    )
    const chart = new Chart()
    const [first, , , , , last] = chart.categories
    // January on the right
    await the(first!).should.be.above(last!)
    // the legend lays out right to left
    await chart.legend!.styleOf('element', 'direction').should.equal('rtl')
    await chart.focus()
    await the(chart.tooltip?.label).should.equal('January')
    await chart.press('ArrowLeft')
    // left moves on along a reversed axis
    await the(chart.tooltip?.label).should.equal('February')
    await a11yAudit()
  })

  test('the chart fills its container and follows its size', async function () {
    class State {
      @tracked width = 300
    }
    const state = new State()
    const style = (width: number) => `width: ${width}px; min-height: 200px`
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} style={{style state.width}} as |chart|>
          <chart.LineChart @data={{chartData}} as |c|>
            <c.Line @dataKey="desktop" />
          </chart.LineChart>
        </ChartContainer>
      </template>,
    )
    const chart = new Chart()
    await chart.read('width').should.equal(300)
    // a min-height over aspect-video (169)
    await chart.read('height').should.equal(200)
    state.width = 640
    await rerender()
    await new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)))
    await settled()
    // a resize redraws it
    await chart.read('width').should.equal(640)
    // aspect-video
    await chart.read('height').should.equal(360)
    await a11yAudit()
  })

  test('parts the block adds or removes later redraw the chart', async function () {
    // Each part registers with the chart as it is built, so one built in a later render (inside
    // an if) must not change what that render has already read: Ember's debug build fails that.
    class State {
      @tracked more = false
    }
    const state = new State()
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} style="width: 400px" as |chart|>
          <chart.LineChart @data={{chartData}} as |c|>
            <c.XAxis @dataKey="month" />
            <c.Line @dataKey="desktop" @stroke="var(--color-desktop)" as |line|>
              {{#if state.more}}
                <line.LabelList @position="top" />
              {{/if}}
            </c.Line>
            {{#if state.more}}
              <c.Line @dataKey="mobile" @stroke="var(--color-mobile)" />
              <c.ChartLegend @content={{component ChartLegendContent}} />
            {{/if}}
          </chart.LineChart>
        </ChartContainer>
      </template>,
    )
    const chart = new Chart()
    const keys = () => chart.series.map(series => series.key)
    await the(keys()).should.eql(['desktop'])
    // no legend yet
    await chart.read('legend').should.be.null()
    await chart.read('labels', 'desktop').should.eql([])
    await chart.read('categories').should.have.length(6)
    const plotHeight = chart.plot.height

    state.more = true
    await rerender()
    await settled()
    // a series added later is drawn
    await the(keys()).should.eql(['desktop', 'mobile'])
    // and a legend
    await the(chart.legend?.labels).should.eql(['Desktop', 'Mobile'])
    // which takes its height from the plot
    await the(chart.plot.height).should.be.below(plotHeight)
    // a label list added to a series' block
    await chart.read('labels', 'desktop').should.eql(['186', '305', '237', '73', '209', '214'])
    await chart.read('categories').should.have.length(6)

    state.more = false
    await rerender()
    await settled()
    // and they go when they are removed
    await the(keys()).should.eql(['desktop'])
    await chart.read('legend').should.be.null()
    await chart.read('labels', 'desktop').should.eql([])
    await the(chart.plot.height).should.equal(plotHeight)
    await a11yAudit()
  })

  test('a config icon replaces the legend swatch and the tooltip indicator', async function () {
    const config = {
      desktop: { label: 'Desktop', color: 'var(--chart-1)', icon: TrendingDown },
      mobile: { label: 'Mobile', color: 'var(--chart-2)', icon: TrendingUp },
    } satisfies ChartConfig
    await render(
      <template>
        <ChartContainer @config={{config}} style="width: 400px" as |chart|>
          <chart.AreaChart @data={{chartData}} as |c|>
            <c.ChartTooltip @content={{component ChartTooltipContent}} />
            <c.ChartLegend @content={{component ChartLegendContent}} />
            <c.Area
              @dataKey="mobile"
              @stackId="a"
              @stroke="var(--color-mobile)"
              @fill="var(--color-mobile)"
            />
            <c.Area
              @dataKey="desktop"
              @stackId="a"
              @stroke="var(--color-desktop)"
              @fill="var(--color-desktop)"
            />
          </chart.AreaChart>
        </ChartContainer>
      </template>,
    )
    const chart = new Chart()
    const legend = chart.legend!
    // sorted by data key, as recharts sorts the legend
    await legend.read('labels').should.eql(['Desktop', 'Mobile'])
    // an icon in place of the swatch
    await the(legend.items[0]!.swatch).should.be.null()
    await chart.styleOf(chart.legendIcon, 'width').should.equal('12px')
    await chart.styleOf(chart.legendIcon, 'height').should.equal('12px')
    await chart.hover(0)
    await the(chart.tooltip!.items[0]!.indicator).should.be.null()
    await chart.styleOf(chart.tooltipIcon, 'width').should.equal('10px')
    await a11yAudit()
  })

  test('stackOffset="expand" stacks to 100%', async function () {
    const data = [
      { month: 'January', desktop: 186, mobile: 80, other: 45 },
      { month: 'February', desktop: 305, mobile: 200, other: 100 },
    ]
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} style="width: 300px" as |chart|>
          <chart.AreaChart @data={{data}} @stackOffset="expand" @margin={{twelve}} as |c|>
            <c.YAxis />
            <c.Area @dataKey="other" @stackId="a" />
            <c.Area @dataKey="mobile" @stackId="a" />
            <c.Area @dataKey="desktop" @stackId="a" />
          </chart.AreaChart>
        </ChartContainer>
      </template>,
    )
    const chart = new Chart()
    const ticks = ['0', '0.25', '0.5', '0.75', '1']
    // fractions of the whole
    await the(chart.yTicks.every(tick => ticks.includes(tick))).should.be.true()
    await the(chart.yTicks.at(-1)).should.equal('1')
    const top = chart.seriesFor('desktop').points.map(point => point.y)
    // the top series reaches 100% in every row
    await the(top).should.eql([chart.plot.y, chart.plot.y])
    await a11yAudit()
  })

  test('a label list labels each point, and a custom dot draws itself', async function () {
    const formatter = (value: string) => value.toUpperCase()
    const margin = { top: 20, left: 12, right: 12 }
    const ColoredDot: TOC<{ Args: DotArgs; Element: Element }> = <template>
      <Dot
        @cx={{@cx}}
        @cy={{@cy}}
        @r={{5}}
        fill={{@payload.fill}}
        stroke={{@payload.fill}}
        data-test-dot
      />
    </template>
    const data = [
      { browser: 'chrome', visitors: 275, fill: 'red' },
      { browser: 'safari', visitors: 200, fill: 'blue' },
    ]
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} style="width: 300px" as |chart|>
          <chart.LineChart @data={{data}} @margin={{margin}} as |c|>
            <c.Line @dataKey="visitors" @dot={{ColoredDot}} as |line|>
              <line.LabelList
                @position="top"
                @offset={{12}}
                @class="fill-foreground"
                @fontSize={{12}}
                @dataKey="browser"
                @formatter={{formatter}}
              />
            </c.Line>
          </chart.LineChart>
        </ChartContainer>
      </template>,
    )
    const chart = new Chart()
    await chart.read('labels', 'visitors').should.eql(['CHROME', 'SAFARI'])
    const [label] = chart.labelTexts
    const [point] = chart.seriesFor('visitors').points
    // 12px above its point
    await the(Math.abs(Number(label!.getAttribute('y')) - (point!.y - 12))).should.be.below(0.001)
    await chart.attributeOf(label!, 'text-anchor').should.equal('middle')
    await chart.attributeOf(label!, 'font-size').should.equal('12')
    const dots = chart.dots('visitors')
    await the(dots).should.have.length(2)
    await chart.attributeOf(dots[0]!, 'data-test-dot').should.not.be.null()
    await chart.attributeOf(dots[0]!, 'fill').should.equal('red')
    await chart.attributeOf(dots[0]!, 'r').should.equal('5')
    await chart.classesOf(dots[0]!).should.include('recharts-dot')
    await a11yAudit()
  })

  test("the chart tooltip's own label formatter and class reach its content", async function () {
    const upper = (value: unknown) => String(value).toUpperCase()
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} style="width: 400px" as |chart|>
          <chart.BarChart @data={{chartData}} as |c|>
            <c.XAxis @dataKey="month" />
            <c.ChartTooltip
              @content={{component ChartTooltipContent indicator="line"}}
              @labelFormatter={{upper}}
              @labelClassName="w-32"
            />
            <c.Bar @dataKey="desktop" @fill="var(--color-desktop)" />
          </chart.BarChart>
        </ChartContainer>
      </template>,
    )
    const chart = new Chart()
    await chart.hover(0)
    const tooltip = chart.tooltip!
    // the tooltip's labelFormatter
    await tooltip.read('label').should.equal('JANUARY')
    // the content's own curried arguments stay
    await tooltip.read('indicator').should.equal('line')
    await tooltip.classesOf(tooltip.part('label')).should.include('w-32')
    await a11yAudit()
  })

  test("a component @formatter draws each entry, as recharts' formatter can return markup", async function () {
    // The shape of upstream's chart-tooltip-advanced: the label, the value with a unit, and a
    // total under the last entry.
    const totalOf = (row: Record<string, unknown> | undefined) => String(row?.['total'])
    const Kcal: TOC<TooltipFormatterSignature> = <template>
      <span data-test-kcal={{@name}}>{{@value}} kcal</span>
      {{#if @index}}<span data-test-total>Total {{totalOf @payload}}</span>{{/if}}
    </template>
    const data = chartData.map(row => ({ ...row, total: row.desktop + row.mobile }))
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} style="width: 400px" as |chart|>
          <chart.BarChart @data={{data}} as |c|>
            <c.XAxis @dataKey="month" />
            <c.ChartTooltip
              @content={{component ChartTooltipContent hideLabel=true formatter=Kcal}}
            />
            <c.Bar @dataKey="desktop" @stackId="a" @fill="var(--color-desktop)" />
            <c.Bar @dataKey="mobile" @stackId="a" @fill="var(--color-mobile)" />
          </chart.BarChart>
        </ChartContainer>
      </template>,
    )
    const chart = new Chart()
    await chart.hover(1)
    const tooltip = chart.tooltip!
    await tooltip.read('items').should.have.length(2)
    await tooltip.textOf(chart.kcalOf('desktop')).should.equal('305 kcal')
    await tooltip.textOf(chart.kcalOf('mobile')).should.equal('200 kcal')
    const totals = chart.totals
    await the(totals).should.have.length(1)
    await tooltip.textOf(totals[0] ?? null).should.equal('Total 505')
    // in place of the indicator, name and value
    await the(tooltip.items.map(item => [item.indicator, item.value])).should.eql([
      [null, null],
      [null, null],
    ])
    await a11yAudit()
  })

  test("the chart tooltip's own @formatter can be a class component, handed the config", async function () {
    class Labelled extends Component<TooltipFormatterSignature> {
      get label(): string {
        return this.args.config[String(this.args.name)]?.label ?? String(this.args.name)
      }
      <template>
        <span data-test-labelled>{{this.label}} {{@value}} ({{@item.color}})</span>
      </template>
    }
    const toText = (value: unknown, name: string | number) => `${String(name)}=${String(value)}`
    const toNothing = () => ''
    const payload = [{ name: 'desktop', value: 186, dataKey: 'desktop', payload: {} }]
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} style="width: 400px" as |chart|>
          <chart.LineChart @data={{chartData}} as |c|>
            <c.XAxis @dataKey="month" />
            <c.ChartTooltip @content={{component ChartTooltipContent}} @formatter={{Labelled}} />
            <c.Line @dataKey="desktop" @stroke="var(--color-desktop)" />
          </chart.LineChart>
        </ChartContainer>
        <div data-test-text>
          <ChartTooltipContent @active={{true}} @payload={{payload}} @formatter={{toText}} />
        </div>
        <div data-test-empty>
          <ChartTooltipContent @active={{true}} @payload={{payload}} @formatter={{toNothing}} />
        </div>
      </template>,
    )
    const chart = new Chart()
    await chart.hover(2)
    await chart.textOf(chart.labelledEntry).should.equal('Desktop 237 (var(--color-desktop))')
    const text = tooltipIn('text')
    // a function still formats the entry as text
    await text.textOf(text.part('item')).should.equal('desktop=186')
    const empty = tooltipIn('empty')
    // an empty result is the entry's text too, as upstream renders it
    await empty.textOf(empty.part('item')).should.equal('')
    await empty.locate(empty.queryPart('name')).should.be.absent()
    await a11yAudit()
  })

  test('the tooltip can start on a row, or be kept hidden (@defaultIndex, @active)', async function () {
    class State {
      @tracked active: boolean | undefined = undefined
    }
    const state = new State()
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} style="width: 400px" as |chart|>
          <chart.LineChart @data={{chartData}} as |c|>
            <c.XAxis @dataKey="month" />
            <c.ChartTooltip
              @content={{component ChartTooltipContent}}
              @defaultIndex={{2}}
              @active={{state.active}}
            />
            <c.Line @dataKey="desktop" @stroke="var(--color-desktop)" />
          </chart.LineChart>
        </ChartContainer>
      </template>,
    )
    const chart = new Chart()
    // shown at @defaultIndex before any pointer
    await the(chart.tooltip?.label).should.equal('March')
    await chart.hover(4)
    // the pointer takes over
    await the(chart.tooltip?.label).should.equal('May')
    await chart.unhover()
    state.active = false
    await rerender()
    await chart.hover(1)
    // @active={{false}} never shows it
    await chart.read('isTooltipVisible').should.be.false()
    await a11yAudit()
  })

  test('a vertical bar chart lays its categories down the y-axis', async function () {
    const margin = { left: -20 }
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} style="width: 400px" as |chart|>
          <chart.BarChart @data={{chartData}} @layout="vertical" @margin={{margin}} as |c|>
            <c.XAxis @type="number" @dataKey="desktop" @hide={{true}} />
            <c.YAxis
              @dataKey="month"
              @type="category"
              @tickLine={{false}}
              @tickMargin={{10}}
              @axisLine={{false}}
              @tickFormatter={{monthAbbr}}
            />
            <c.ChartTooltip @content={{component ChartTooltipContent}} />
            <c.Bar @dataKey="desktop" @fill="var(--color-desktop)" @radius={{5}} />
          </chart.BarChart>
        </ChartContainer>
      </template>,
    )
    const chart = new Chart()
    await chart.read('yTicks').should.eql(['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'])
    const bars = await Promise.all(chart.bars('desktop').map(bar => chart.boxOf(bar)))
    // January above February
    await the(bars[0]!.top).should.be.below(bars[1]!.top)
    // February (305) longer than January (186)
    await the(bars[1]!.width).should.be.above(bars[0]!.width)
    await chart.hover(1)
    await the(chart.tooltip?.label).should.equal('February')
    await chart.unhover()
    await chart.focus()
    // focus shows the first row
    await the(chart.tooltip?.label).should.equal('January')
    await chart.press('ArrowRight')
    // ArrowRight moves down to the next row (recharts 3's moves up; see the guide)
    await the(chart.tooltip?.label).should.equal('February')
    await chart.press('ArrowLeft')
    await the(chart.tooltip?.label).should.equal('January')
    await a11yAudit()
  })

  test('ChartTooltipContent renders on its own, with labelKey, nameKey and formatters', async function () {
    const payload = [
      {
        name: 'chrome',
        value: 1286,
        dataKey: 'visitors',
        payload: { browser: 'chrome', fill: 'var(--chart-1)' },
      },
    ]
    const config = {
      visitors: { label: 'Total Visitors' },
      chrome: { label: 'Chrome', color: 'var(--chart-1)' },
    } satisfies ChartConfig
    const labelFormatter = (value: unknown) => `→ ${String(value)}`
    await render(
      <template>
        <ChartTooltipContent
          @active={{true}}
          @payload={{payload}}
          @label="ignored"
          @config={{config}}
          @labelKey="visitors"
          @nameKey="browser"
          @labelFormatter={{labelFormatter}}
        />
        <ChartTooltipContent @active={{false}} @payload={{payload}} @label="hidden" />
      </template>,
    )
    const tooltips = ChartTooltipHarness.findAll()
    // an inactive tooltip draws nothing
    await the(tooltips).should.have.length(1)
    const tooltip = tooltips[0]!
    // labelKey finds the config label; labelFormatter formats it
    await tooltip.read('label').should.equal('→ Total Visitors')
    // nameKey finds the row's browser in the config
    await tooltip.read('names').should.eql(['Chrome'])
    // numbers are formatted
    await tooltip.read('entryValues').should.eql(['1,286'])
    // a dot
    await tooltip.styleOf(tooltip.items[0]!.indicator, 'width').should.equal('10px')
    await tooltip.styleOf(tooltip.items[0]!.indicator, 'height').should.equal('10px')
    await tooltip.classesOf('element').should.include('jn-chart-tooltip')
    await tooltip.styleOf('element', 'font-size').should.equal('12px')
    await a11yAudit()
  })

  test('ChartStyle writes nothing for a config without colours', async function () {
    const config = { views: { label: 'Views' } } satisfies ChartConfig
    await render(
      <template>
        <div data-test-style><ChartStyle @id="x" @config={{config}} /></div>
      </template>,
    )
    await the([...fixture('style').element.getElementsByTagName('style')]).should.have.length(0)
    await a11yAudit()
  })
})
