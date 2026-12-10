import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import type { TOC } from '@ember/component/template-only'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  ChartContainer,
  ChartLegendContent,
  ChartTooltipContent,
  type ChartConfig,
  type PolarAngleAxisTickArgs,
} from '@ember-joinery/chart'
import { the } from '@ember-joinery/test-support'
import { Radar } from 'test-app/tests/helpers/harnesses/components/chart-radar'

// The data and config of shadcn's radar charts (registry/new-york-v4/charts/chart-radar-*).
const desktopData = [
  { month: 'January', desktop: 186 },
  { month: 'February', desktop: 305 },
  { month: 'March', desktop: 237 },
  { month: 'April', desktop: 273 },
  { month: 'May', desktop: 209 },
  { month: 'June', desktop: 214 },
]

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

// The gallery's charts are 229px square (`aspect-square max-h-[250px]` in their card).
const square = 'width: 229px; height: 229px; aspect-ratio: auto'

// What recharts 3.8 draws for the same charts at the same size (dumped from the parity app), so
// these tests hold Joinery's geometry to recharts'.
const RECHARTS = {
  default: {
    polygon:
      'M114.5,63.5825L186.8077,72.7531L170.6866,146.9394L114.5,189.2337L64.9514,143.1069L63.7661,85.2088L114.5,63.5825Z',
    ring: 'M 114.5,92.6L 133.4659563428792,103.55L 133.4659563428792,125.45L 114.5,136.4L 95.53404365712079,125.45L 95.5340436571208,103.55Z',
    axisLine:
      'M114.5,26.9L190.3638,70.7L190.3638,158.3L114.5,202.1L38.6362,158.3L38.6362,70.7L114.5,26.9Z',
    ticks: [
      ['114.5', '18.900000000000006', 'middle', '0em', 'January'],
      ['197.29202860179234', '66.70000000000002', 'start', '0.355em', 'February'],
      ['197.29202860179234', '162.29999999999998', 'start', '0.355em', 'March'],
      ['114.5', '210.1', 'middle', '0.71em', 'April'],
      ['31.70797139820766', '162.29999999999998', 'end', '0.355em', 'May'],
      ['31.707971398207675', '66.69999999999999', 'end', '0.355em', 'June'],
    ],
  },
  dots: [
    ['114.5', '63.582499999999996'],
    ['186.807708557227', '72.75312500000001'],
    ['170.68664566577965', '146.93937499999998'],
    ['114.5', '189.23375'],
    ['64.95143905422808', '143.106875'],
    ['63.766066782798134', '85.20875'],
  ],
  multiple: {
    desktop:
      'M114.5,63.5825L186.8077,72.7531L170.6866,146.9394L114.5,134.4837L64.9514,143.1069L63.7661,85.2088L114.5,63.5825Z',
    mobile:
      'M114.5,92.6L161.9149,87.125L142.9489,130.925L114.5,166.5125L83.6803,132.2938L81.3096,95.3375L114.5,92.6Z',
  },
  labelCustom: {
    desktop:
      'M114.5,65.9075L183.506,74.6594L168.121,145.4581L114.5,133.5713L67.2139,141.8006L66.0827,86.5463L114.5,65.9075Z',
    // Upstream's tick draws January 10px higher than it is handed; this test's tick doesn't.
    ticks: [
      ['114.5', '22.900000000000006', 'middle'],
      ['193.82792698665457', '68.70000000000002', 'start'],
      ['193.82792698665457', '160.29999999999998', 'start'],
      ['114.5', '206.1', 'middle'],
      ['35.172073013345425', '160.29999999999998', 'end'],
      ['35.172073013345425', '68.69999999999999', 'end'],
    ],
  },
  radius: [
    ['rotate(30, 114.5, 114.5)', '0'],
    ['rotate(30, 125.45, 95.5340436571208)', '80'],
    ['rotate(30, 136.4, 76.5680873142416)', '160'],
    ['rotate(30, 147.35, 57.60213097136239)', '240'],
    ['rotate(30, 158.3, 38.63617462848319)', '320'],
  ],
}

const dot = { r: 4, fillOpacity: 1 }
const fillClass = 'fill-(--color-desktop) opacity-20'
const ninety = [90]
const tenAround = { top: 10, right: 10, bottom: 10, left: 10 }

module('Integration | components | chart-radar', function (hooks) {
  setupRenderingTest(hooks)

  test('a radar chart draws the grid, polygon and angle axis recharts draws', async function () {
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} @name="radar" style={{square}} as |chart|>
          <chart.RadarChart @data={{desktopData}} as |c|>
            <c.ChartTooltip @cursor={{false}} @content={{component ChartTooltipContent}} />
            <c.PolarAngleAxis @dataKey="month" />
            <c.PolarGrid />
            <c.Radar @dataKey="desktop" @fill="var(--color-desktop)" @fillOpacity={{0.6}} />
          </chart.RadarChart>
        </ChartContainer>
      </template>,
    )
    const chart = new Radar('radar')
    await chart.read('width').should.equal(229)
    await chart.read('layout').should.equal('centric')
    // centric like a pie's, but not a pie chart
    await chart.read('isPie').should.be.false()
    // the ring: 80% of the largest radius the margins leave, from 12 o'clock clockwise
    await chart.read('ring').should.eql({
      cx: 114.5,
      cy: 114.5,
      innerRadius: 0,
      outerRadius: 87.6,
      startAngle: 90,
      endAngle: -270,
    })
    // a spoke per month
    await chart.read('categories').should.eql([90, 30, -30, -90, -150, -210])

    const radar = chart.seriesFor('desktop')
    await the<string>(radar.type).should.equal('radar')
    await chart.attributeOf(chart.polygon('desktop'), 'd').should.equal(RECHARTS.default.polygon)
    await chart.attributeOf(chart.polygon('desktop'), 'fill').should.equal('var(--color-desktop)')
    await chart.attributeOf(chart.polygon('desktop'), 'fill-opacity').should.equal('0.6')
    await chart.classesOf(chart.polygon('desktop')).should.include('recharts-polygon')
    await chart.attributeOf(chart.polygon('desktop'), 'stroke').should.be.null()
    await chart.classesOf(radar.element).should.include('recharts-radar')

    const grid = chart.polarGrid!
    await the(grid.type).should.equal('polygon')
    // a ring at each of the radius axis's nice ticks (0 to 320)
    await the(grid.radii).should.eql([0, 21.9, 43.8, 65.69999999999999, 87.6])
    await chart.attributeOf(grid.rings[1]!, 'd').should.equal(RECHARTS.default.ring)
    await chart.attributeOf(grid.rings[1]!, 'stroke').should.equal('#ccc')
    // a spoke at each month
    await the(grid.angles).should.eql([90, 30, -30, -90, -150, -210])
    await chart.attributeOf(grid.spokes[0]!, 'x2').should.equal('114.5')
    await chart.attributeOf(grid.spokes[0]!, 'y2').should.equal('26.900000000000006')
    // the chart's CSS turns the grid's #ccc into --border
    await chart.styleOf(grid.rings[1]!, 'stroke').should.not.equal('rgb(204, 204, 204)')

    await chart
      .read('angleTicks')
      .should.eql(['January', 'February', 'March', 'April', 'May', 'June'])
    const texts = chart.angleTexts
    // each label at its tick mark's end, anchored away from the ring
    await the(
      texts.map(text => [
        text.getAttribute('x'),
        text.getAttribute('y'),
        text.getAttribute('text-anchor'),
        chart.tspanOf(text).getAttribute('dy'),
        text.textContent,
      ]),
    ).should.eql(RECHARTS.default.ticks)
    await chart.attributeOf(texts[0]!, 'fill').should.equal('#808080')
    await chart.classesOf(texts[0]).should.include('recharts-polar-angle-axis-tick-value')
    await chart.attributeOf('angleAxisLine', 'd').should.equal(RECHARTS.default.axisLine)
    await chart.attributeOf('angleAxisLine', 'stroke').should.be.null()
    // no dots by default
    await chart.read('dots', 'desktop').should.eql([])
    await a11yAudit()
  })

  test("a radar's dots, and the grid's circles, spokes and rings", async function () {
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} @name="dots" style={{square}} as |chart|>
          <chart.RadarChart @data={{desktopData}} as |c|>
            <c.PolarGrid @gridType="circle" @radialLines={{false}} />
            <c.PolarAngleAxis @dataKey="month" />
            <c.Radar
              @dataKey="desktop"
              @fill="var(--color-desktop)"
              @fillOpacity={{0.6}}
              @dot={{dot}}
            />
          </chart.RadarChart>
        </ChartContainer>
        <ChartContainer @config={{chartConfig}} @name="custom" style={{square}} as |chart|>
          <chart.RadarChart @data={{desktopData}} as |c|>
            <c.PolarGrid @radialLines={{false}} @polarRadius={{ninety}} @strokeWidth={{1}} />
            <c.PolarAngleAxis @dataKey="month" />
            <c.Radar @dataKey="desktop" @fill="var(--color-desktop)" />
          </chart.RadarChart>
        </ChartContainer>
        <ChartContainer @config={{chartConfig}} @name="filled" style={{square}} as |chart|>
          <chart.RadarChart @data={{desktopData}} as |c|>
            <c.PolarGrid @class={{fillClass}} />
            <c.PolarAngleAxis @dataKey="month" />
            <c.Radar @dataKey="desktop" @fill="var(--color-desktop)" />
          </chart.RadarChart>
        </ChartContainer>
      </template>,
    )
    const dots = new Radar('dots')
    // a dot at each point
    await the(
      dots.dots('desktop').map(circle => [circle.getAttribute('cx'), circle.getAttribute('cy')]),
    ).should.eql(RECHARTS.dots)
    await dots.classesOf(dots.dots('desktop')[0]).should.include('recharts-radar-dot')
    await dots.attributeOf(dots.dots('desktop')[0]!, 'r').should.equal('4')
    await dots.attributeOf(dots.dots('desktop')[0]!, 'fill').should.equal('var(--color-desktop)')
    await dots.attributeOf(dots.dots('desktop')[0]!, 'fill-opacity').should.equal('1')
    const circles = dots.polarGrid!
    await the(circles.type).should.equal('circle')
    // no spokes
    await the(circles.spokes).should.eql([])
    await dots.attributeOf(circles.rings[4]!, 'r').should.equal('87.6')
    await dots.classesOf(circles.rings[4]).should.include('recharts-polar-grid-concentric-circle')

    const custom = new Radar('custom').polarGrid!
    // one ring, at the radius given
    await the(custom.radii).should.eql([90])
    await dots.attributeOf(custom.rings[0]!, 'stroke-width').should.equal('1')

    const filled = new Radar('filled').polarGrid!
    // the grid's class on each ring
    await dots.classesOf(filled.rings[2]).should.include('opacity-20')
    // …and on each spoke, as recharts puts it
    await dots.classesOf(filled.spokes[2]).should.include('opacity-20')
    await a11yAudit()
  })

  test('two radars, a legend and lines only', async function () {
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} @name="multiple" style={{square}} as |chart|>
          <chart.RadarChart @data={{chartData}} as |c|>
            <c.ChartTooltip
              @cursor={{false}}
              @content={{component ChartTooltipContent indicator="line"}}
            />
            <c.PolarAngleAxis @dataKey="month" />
            <c.PolarGrid />
            <c.Radar @dataKey="desktop" @fill="var(--color-desktop)" @fillOpacity={{0.6}} />
            <c.Radar @dataKey="mobile" @fill="var(--color-mobile)" />
            <c.ChartLegend @content={{component ChartLegendContent}} />
          </chart.RadarChart>
        </ChartContainer>
        <ChartContainer @config={{chartConfig}} @name="lines" style={{square}} as |chart|>
          <chart.RadarChart @data={{chartData}} as |c|>
            <c.PolarGrid @radialLines={{false}} />
            <c.Radar
              @dataKey="mobile"
              @fill="var(--color-mobile)"
              @fillOpacity={{0}}
              @stroke="var(--color-mobile)"
              @strokeWidth={{2}}
            />
          </chart.RadarChart>
        </ChartContainer>
      </template>,
    )
    const chart = new Radar('multiple')
    await the(chart.series.map(series => series.key)).should.eql(['desktop', 'mobile'])
    await chart.attributeOf(chart.polygon('mobile'), 'fill').should.equal('var(--color-mobile)')
    // the legend names each radar
    await the(chart.legend?.labels).should.eql(['Desktop', 'Mobile'])
    // the legend sits in the bottom margin
    await the(chart.legendWrapper!.style.bottom).should.equal('5px')

    const lines = new Radar('lines')
    await lines.attributeOf(lines.polygon('mobile'), 'fill-opacity').should.equal('0')
    await lines.attributeOf(lines.polygon('mobile'), 'stroke').should.equal('var(--color-mobile)')
    await lines.attributeOf(lines.polygon('mobile'), 'stroke-width').should.equal('2')
    await the(lines.polarGrid!.spokes).should.have.length(0)
    // no angle axis drawn without one
    await lines.read('angleTicks').should.eql([])
    await a11yAudit()
  })

  test('the geometry matches recharts with two radars and a margin', async function () {
    const Tick: TOC<{ Args: PolarAngleAxisTickArgs; Element: SVGElement }> = <template>
      <text x={{@x}} y={{@y}} text-anchor={{@textAnchor}} stroke={{@stroke}}>
        <tspan>{{@value}}</tspan>
      </text>
    </template>
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} @name="custom" style={{square}} as |chart|>
          <chart.RadarChart @data={{chartData}} @margin={{tenAround}} as |c|>
            <c.PolarAngleAxis @dataKey="month" @tick={{Tick}} />
            <c.PolarGrid />
            <c.Radar @dataKey="desktop" @fill="var(--color-desktop)" @fillOpacity={{0.6}} />
            <c.Radar @dataKey="mobile" @fill="var(--color-mobile)" />
          </chart.RadarChart>
        </ChartContainer>
        <ChartContainer @config={{chartConfig}} @name="multiple" style={{square}} as |chart|>
          <chart.RadarChart @data={{chartData}} as |c|>
            <c.Radar @dataKey="desktop" @fill="var(--color-desktop)" />
            <c.Radar @dataKey="mobile" @fill="var(--color-mobile)" />
          </chart.RadarChart>
        </ChartContainer>
      </template>,
    )
    const custom = new Radar('custom')
    await custom
      .attributeOf(custom.polygon('desktop'), 'd')
      .should.equal(RECHARTS.labelCustom.desktop)
    const texts = custom.angleTexts
    // a custom tick is handed where recharts puts its label
    await the(
      texts.map(text => [
        text.getAttribute('x'),
        text.getAttribute('y'),
        text.getAttribute('text-anchor'),
      ]),
    ).should.eql(RECHARTS.labelCustom.ticks)
    await custom.attributeOf(texts[0]!, 'stroke').should.equal('none')
    await custom.textOf(texts[0]).should.equal('January')
    // the harness reads a custom tick too
    await the(custom.angleTicks[1]).should.eql('February')

    const multiple = new Radar('multiple')
    await multiple
      .attributeOf(multiple.polygon('desktop'), 'd')
      .should.equal(RECHARTS.multiple.desktop)
    await multiple
      .attributeOf(multiple.polygon('mobile'), 'd')
      .should.equal(RECHARTS.multiple.mobile)
    await a11yAudit()
  })

  test("a radius axis at an angle, with recharts' labels", async function () {
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} @name="radius" style={{square}} as |chart|>
          <chart.RadarChart @data={{chartData}} as |c|>
            <c.PolarGrid />
            <c.Radar @dataKey="desktop" @fill="var(--color-desktop)" @fillOpacity={{0.6}} />
            <c.Radar @dataKey="mobile" @fill="var(--color-mobile)" />
            <c.PolarRadiusAxis
              @angle={{60}}
              @stroke="var(--foreground)"
              @orientation="middle"
              @axisLine={{false}}
            />
          </chart.RadarChart>
        </ChartContainer>
      </template>,
    )
    const chart = new Radar('radius')
    await chart.read('radiusTicks').should.eql(['0', '80', '160', '240', '320'])
    const texts = chart.radiusTexts
    // each label along the axis, turned to read across it
    await the(texts.map(text => [text.getAttribute('transform'), text.textContent])).should.eql(
      RECHARTS.radius,
    )
    await chart.attributeOf(texts[1]!, 'text-anchor').should.equal('middle')
    await chart.attributeOf(texts[1]!, 'fill').should.equal('var(--foreground)')
    await chart.locate('radiusAxisLine').should.be.absent()
    // no angle axis: the chart numbers the rows
    await chart.read('angleTicks').should.eql([])
    await a11yAudit()
  })

  test('the tooltip follows the pointer round the chart, with active dots', async function () {
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} @name="tooltip" style={{square}} as |chart|>
          <chart.RadarChart @data={{chartData}} as |c|>
            <c.ChartTooltip
              @isAnimationActive={{false}}
              @content={{component ChartTooltipContent indicator="line"}}
            />
            <c.PolarAngleAxis @dataKey="month" />
            <c.Radar @dataKey="desktop" @fill="var(--color-desktop)" />
            <c.Radar @dataKey="mobile" @fill="var(--color-mobile)" />
          </chart.RadarChart>
        </ChartContainer>
      </template>,
    )
    const chart = new Radar('tooltip')
    await chart.read('isTooltipVisible').should.be.false()
    await chart.hover(1)
    await chart.read('isTooltipVisible').should.be.true()
    await the(chart.tooltip?.label).should.equal('February')
    // sorted by name
    await the(chart.tooltip?.names).should.eql(['Desktop', 'Mobile'])
    await the(chart.tooltip?.entryValues).should.eql(['305', '200'])
    // a dot on each radar at the row
    await chart.read('activeDots').should.have.length(2)
    await chart.attributeOf(chart.activeDots[0]!, 'stroke').should.equal('#fff')
    await chart.attributeOf(chart.activeDots[0]!, 'fill').should.equal('var(--color-desktop)')
    await chart.attributeOf(chart.activeDots[0]!, 'r').should.equal('4')
    await chart.classesOf('cursor').should.include('recharts-curve')
    // a cursor along the row's spoke, recharts' default
    await chart
      .attributeOf('cursor', 'd')
      .should.equal('M114.5,114.5L190.36382537151684,70.70000000000002')
    await chart.hover(3)
    await the(chart.tooltip?.label).should.equal('April')
    await chart.unhover()
    await chart.read('isTooltipVisible').should.be.false()
    await chart.read('activeDots').should.have.length(0)
    await a11yAudit()
  })

  test('the keyboard moves the tooltip from row to row', async function () {
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} @name="keys" style={{square}} as |chart|>
          <chart.RadarChart @data={{chartData}} as |c|>
            <c.ChartTooltip @cursor={{false}} @content={{component ChartTooltipContent}} />
            <c.PolarAngleAxis @dataKey="month" />
            <c.Radar @dataKey="desktop" @fill="var(--color-desktop)" />
          </chart.RadarChart>
        </ChartContainer>
      </template>,
    )
    const chart = new Radar('keys')
    await chart.attributeOf('surface', 'role').should.equal('application')
    await chart.attributeOf('surface', 'tabindex').should.equal('0')
    await chart.focus()
    // focus shows the first row
    await the(chart.tooltip?.label).should.equal('January')
    const [point] = chart.seriesFor('desktop').points
    // the tooltip points at the radar's point on the row, 10px below it
    await the(Math.abs(chart.tooltipPosition!.y - (point!.y + 10)) < 1).should.be.true()
    await chart.press('ArrowRight')
    await the(chart.tooltip?.label).should.equal('February')
    await chart.press('ArrowLeft')
    await the(chart.tooltip?.label).should.equal('January')
    await chart.press('ArrowLeft')
    // it stops at the first row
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

  test('@accessibilityLayer={{false}} and @defaultIndex', async function () {
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} @name="quiet" style={{square}} as |chart|>
          <chart.RadarChart @data={{chartData}} @accessibilityLayer={{false}} as |c|>
            <c.ChartTooltip @defaultIndex={{2}} @content={{component ChartTooltipContent}} />
            <c.PolarAngleAxis @dataKey="month" />
            <c.Radar @dataKey="desktop" @fill="var(--color-desktop)" />
          </chart.RadarChart>
        </ChartContainer>
      </template>,
    )
    const chart = new Radar('quiet')
    await chart.attributeOf('surface', 'role').should.be.null()
    await chart.attributeOf('surface', 'tabindex').should.be.null()
    // the row it starts at
    await the(chart.tooltip?.label).should.equal('March')
    await a11yAudit()
  })

  test('right to left, the chart draws as in left to right, as recharts does (RTL)', async function () {
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} @name="ltr" style={{square}} as |chart|>
          <chart.RadarChart @data={{desktopData}} as |c|>
            <c.PolarAngleAxis @dataKey="month" />
            <c.Radar @dataKey="desktop" @fill="var(--color-desktop)" @fillOpacity={{0.6}} />
            <c.ChartLegend @content={{component ChartLegendContent}} />
          </chart.RadarChart>
        </ChartContainer>
        <DirectionProvider @dir="rtl">
          <ChartContainer @config={{chartConfig}} @name="rtl" style={{square}} as |chart|>
            <chart.RadarChart @data={{desktopData}} as |c|>
              <c.ChartTooltip @content={{component ChartTooltipContent}} />
              <c.PolarAngleAxis @dataKey="month" />
              <c.Radar @dataKey="desktop" @fill="var(--color-desktop)" @fillOpacity={{0.6}} />
              <c.ChartLegend @content={{component ChartLegendContent}} />
            </chart.RadarChart>
          </ChartContainer>
        </DirectionProvider>
      </template>,
    )
    const chart = new Radar('rtl')
    const ltr = new Radar('ltr')
    // the same polygon
    await chart
      .attributeOf(chart.polygon('desktop'), 'd')
      .should.equal(ltr.polygon('desktop').getAttribute('d')!)
    // clockwise from the top
    await chart.read('categories').should.eql([90, 30, -30, -90, -150, -210])
    // the legend lays out right to left
    await ltr.styleOf(chart.legend!.element, 'direction').should.equal('rtl')
    await chart.focus()
    await chart.press('ArrowRight')
    // ArrowRight moves on to the next row
    await the(chart.tooltip?.label).should.equal('February')
    await ltr.styleOf(chart.tooltip!.element, 'direction').should.equal('rtl')
    await a11yAudit()
  })

  test('PolarChartHarness reads the chart outside a container', async function () {
    const side = 229
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} as |chart|>
          <chart.RadarChart
            @data={{desktopData}}
            @width={{side}}
            @height={{side}}
            @title="Visitors"
            as |c|
          >
            <c.PolarAngleAxis @dataKey="month" />
            <c.Radar @dataKey="desktop" @fillOpacity={{0.6}} />
          </chart.RadarChart>
        </ChartContainer>
      </template>,
    )
    const chart = new Radar()
    // a fixed size
    await chart.read('width').should.equal(229)
    await chart.textOf('surfaceTitle').should.equal('Visitors')
    await chart.attributeOf(chart.polygon('desktop'), 'd').should.equal(RECHARTS.default.polygon)
    await a11yAudit()
  })
})
