import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { findAll, render } from '@ember/test-helpers'
import {
  AreaChart,
  BarChart,
  ChartContainer,
  LineChart,
  PieChart,
  RadarChart,
  RadialBarChart,
} from '@ember-joinery/chart'
import type { LabelPosition } from '@ember-joinery/chart'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import { the } from '@ember-joinery/test-support'

const months = [
  { month: 'January', desktop: 100, mobile: 40 },
  { month: 'February', desktop: 200, mobile: 80 },
  { month: 'March', desktop: 150, mobile: 60 },
]
const gaps = [
  { month: 'January', desktop: 100, mobile: 40 },
  { month: 'February', desktop: null, mobile: 80 },
  { month: 'March', desktop: 150, mobile: 60 },
]
const mixed = [
  { month: 'January', desktop: 100 },
  { month: 'February', desktop: -100 },
]

/** An attribute of each element that matches. */
const each = (selector: string, attribute: string) =>
  findAll(selector).map(element => element.getAttribute(attribute))

/** Where a label sits: its x and y, whole, its anchor, and its line's shift. */
const placed = (selector: string) =>
  findAll(selector).map(text =>
    [
      Math.round(Number(text.getAttribute('x'))),
      Math.round(Number(text.getAttribute('y'))),
      text.getAttribute('text-anchor'),
      text.querySelector('tspan')!.getAttribute('dy'),
    ].join(' '),
  )

const label = '[data-test-jn-part="label"]'
const noMargin = { top: 0 }

module('Integration | components | chart arguments', function (hooks) {
  setupRenderingTest(hooks)

  // The first bar runs up from the middle of a 200 x 200 chart, the second one down.
  const barLabels: [LabelPosition, string, string][] = [
    ['top', '50 -5 middle 0em', '150 205 middle 0.71em'],
    ['bottom', '50 105 middle 0.71em', '150 95 middle 0em'],
    ['insideTop', '50 5 middle 0.71em', '150 195 middle 0em'],
    ['insideBottom', '50 95 middle 0em', '150 105 middle 0.71em'],
    ['left', '35 50 end 0.355em', '135 150 end 0.355em'],
    ['right', '65 50 start 0.355em', '165 150 start 0.355em'],
    ['insideLeft', '45 50 start 0.355em', '145 150 start 0.355em'],
    ['insideRight', '55 50 end 0.355em', '155 150 end 0.355em'],
    ['center', '50 50 middle 0.355em', '150 150 middle 0.355em'],
  ]
  for (const [position, up, down] of barLabels) {
    test(`a LabelList at ${position} of a bar up and a bar down`, async function () {
      await render(
        <template>
          <BarChart @data={{mixed}} @width={{200}} @height={{200}} @margin={{noMargin}} as |c|>
            <c.Bar @dataKey="desktop" @barSize={{20}} as |bar|>
              <bar.LabelList @position={{position}} />
            </c.Bar>
          </BarChart>
        </template>,
      )
      await the(placed(label)).should.eql([up, down])
    })
  }

  test('a legend goes where its arguments put it', async function () {
    const style = () => {
      const { top, bottom, left, right, width } =
        new ChartHarness().legend!.element.closest<HTMLElement>('.recharts-legend-wrapper')!.style
      return { top, bottom, left, right, width }
    }
    await render(
      <template>
        <LineChart @data={{months}} @width={{400}} @height={{200}} as |c|>
          <c.ChartLegend @verticalAlign="top" @align="left" />
          <c.Line @dataKey="desktop" />
        </LineChart>
      </template>,
    )
    await the(style()).should.eql({
      top: '5px',
      bottom: '',
      left: '5px',
      right: '',
      width: '390px',
    })
    await render(
      <template>
        <LineChart @data={{months}} @width={{400}} @height={{200}} as |c|>
          <c.ChartLegend @verticalAlign="bottom" @align="right" @layout="vertical" />
          <c.Line @dataKey="desktop" />
        </LineChart>
      </template>,
    )
    await the(style()).should.eql({ top: '', bottom: '5px', left: '', right: '5px', width: 'auto' })
    await render(
      <template>
        <LineChart @data={{months}} @width={{400}} @height={{200}} as |c|>
          <c.ChartLegend @verticalAlign="middle" @layout="vertical" />
          <c.Line @dataKey="desktop" />
        </LineChart>
      </template>,
    )
    const box = new ChartHarness().legend!.element.closest<HTMLElement>('.recharts-legend-wrapper')!
    await the(Math.round(parseFloat(box.style.left) * 2 + box.offsetWidth)).should.equal(400)
    await the(Math.round(parseFloat(box.style.top) * 2 + box.offsetHeight)).should.equal(200)
  })

  test('a series without colours takes the colours of recharts, in its marks and entries', async function () {
    await render(
      <template>
        <AreaChart @data={{months}} @width={{400}} @height={{200}} as |c|>
          <c.ChartTooltip @defaultIndex={{0}} />
          <c.ChartLegend />
          <c.Area @dataKey="desktop" />
          <c.Area @dataKey="mobile" @stroke="none" @fill="teal" />
          <c.Line @dataKey="mobile" @name="line" />
        </AreaChart>
      </template>,
    )
    const chart = new ChartHarness()
    await the(chart.seriesFor('desktop').fill).should.equal('#3182bd')
    await the(chart.seriesFor('desktop').stroke).should.equal('#3182bd')
    // By name: the area without a colour, the line, and the area whose stroke is `none`.
    const swatches = chart.legend!.items.map(item => item.swatch!.style.backgroundColor)
    await the(swatches).should.eql(['rgb(49, 130, 189)', 'rgb(49, 130, 189)', 'teal'])
    await the(chart.activeDots.map(dot => dot.getAttribute('fill'))).should.eql([
      '#3182bd',
      'teal',
      '#3182bd',
    ])
  })

  test('@connectNulls joins a line over a missing value, and @filterNull={{false}} lists it', async function () {
    await render(
      <template>
        <ChartContainer as |chart|><chart.LineChart
            @data={{gaps}}
            @width={{400}}
            @height={{200}}
            as |c|
          >
            <c.ChartTooltip @defaultIndex={{1}} />
            <c.Line @dataKey="desktop" />
            <c.Line @dataKey="mobile" />
          </chart.LineChart></ChartContainer>
      </template>,
    )
    const broken = new ChartHarness()
    await the(broken.seriesFor('desktop').path!.match(/M/g)!.length).should.equal(2)
    await the(broken.tooltip!.names).should.eql(['mobile'])
    await render(
      <template>
        <ChartContainer as |chart|><chart.LineChart
            @data={{gaps}}
            @width={{400}}
            @height={{200}}
            as |c|
          >
            <c.ChartTooltip @defaultIndex={{1}} @filterNull={{false}} />
            <c.Line @dataKey="desktop" @connectNulls={{true}} />
            <c.Line @dataKey="mobile" />
          </chart.LineChart></ChartContainer>
      </template>,
    )
    const chart = new ChartHarness()
    await the(chart.seriesFor('desktop').path!.match(/M/g)!.length).should.equal(1)
    await the(chart.tooltip!.names).should.eql(['desktop', 'mobile'])
  })

  test('the cursor takes its attributes from @cursor', async function () {
    const cursor = { stroke: 'red', strokeWidth: 3, fill: 'gold' }
    await render(
      <template>
        <LineChart @data={{months}} @width={{400}} @height={{200}} as |c|>
          <c.ChartTooltip @defaultIndex={{0}} @cursor={{cursor}} />
          <c.Line @dataKey="desktop" />
        </LineChart>
        <BarChart @data={{months}} @width={{400}} @height={{200}} as |c|>
          <c.ChartTooltip @defaultIndex={{0}} @cursor={{cursor}} />
          <c.Bar @dataKey="desktop" />
        </BarChart>
        <RadarChart @data={{months}} @width={{200}} @height={{200}} as |c|>
          <c.ChartTooltip @defaultIndex={{0}} @cursor={{cursor}} />
          <c.PolarAngleAxis @dataKey="month" />
          <c.Radar @dataKey="desktop" />
        </RadarChart>
      </template>,
    )
    const cursors = '[data-test-jn-part="cursor"]'
    await the(each(cursors, 'stroke')).should.eql(['red', 'none', 'red'])
    await the(each(cursors, 'stroke-width')).should.eql(['3', null, '3'])
    await the(each(cursors, 'fill')).should.eql(['none', 'gold', 'none'])
  })

  test('an angle axis inside a circle, over a filled grid', async function () {
    await render(
      <template>
        <RadarChart @data={{months}} @width={{200}} @height={{200}} as |c|>
          <c.PolarGrid @fill="wheat" />
          <c.PolarAngleAxis
            @dataKey="month"
            @orientation="inner"
            @axisLineType="circle"
            @tickLine={{false}}
          />
          <c.Radar @dataKey="desktop" />
        </RadarChart>
      </template>,
    )
    const grid = '.recharts-polar-grid-concentric'
    await the(each(`${grid} path[fill="wheat"]`, 'd').length).should.equal(1)
    await the(each('circle.recharts-polar-angle-axis-line', 'r')).should.eql(['76'])
    await the(findAll('.recharts-polar-angle-axis-tick-line').length).should.equal(0)
    // The labels run into the ring: from the right to the left, and from the left to the right.
    await the(each('.recharts-polar-angle-axis-tick-value', 'text-anchor')).should.eql([
      'middle',
      'end',
      'start',
    ])
    await render(
      <template>
        <RadarChart @data={{months}} @width={{200}} @height={{200}} as |c|>
          <c.PolarGrid @gridType="circle" @fill="wheat" />
          <c.PolarAngleAxis @dataKey="month" @axisLine={{false}} />
          <c.Radar @dataKey="desktop" />
        </RadarChart>
      </template>,
    )
    await the(each(`${grid} circle[fill="wheat"]`, 'r')).should.eql(['76'])
    await the(findAll('.recharts-polar-angle-axis-line').length).should.equal(0)
    await the(each('.recharts-polar-angle-axis-tick-value', 'text-anchor')).should.eql([
      'middle',
      'start',
      'end',
    ])
  })

  for (const [orientation, anchor] of [
    ['left', 'end'],
    ['right', 'start'],
    ['middle', 'middle'],
  ] as const) {
    test(`a radius axis with its labels at ${orientation}`, async function () {
      await render(
        <template>
          <RadarChart @data={{months}} @width={{200}} @height={{200}} as |c|>
            <c.PolarRadiusAxis @orientation={{orientation}} @axisLine={{false}} />
            <c.Radar @dataKey="desktop" />
          </RadarChart>
        </template>,
      )
      const anchors = each('.recharts-polar-radius-axis-tick-value', 'text-anchor')
      await the([...new Set(anchors)]).should.eql([anchor])
      await the(findAll('.recharts-polar-radius-axis-line').length).should.equal(0)
    })
  }

  test("a radar's dots and active dots take attributes of their own", async function () {
    const dot = { r: 7, class: 'mine' }
    const activeDot = { fill: 'gold', fillOpacity: 0.5 }
    await render(
      <template>
        <RadarChart @data={{months}} @width={{200}} @height={{200}} as |c|>
          <c.ChartTooltip @defaultIndex={{0}} />
          <c.PolarAngleAxis @dataKey="month" />
          <c.Radar @dataKey="desktop" @fill="teal" @dot={{dot}} @activeDot={{activeDot}} />
        </RadarChart>
      </template>,
    )
    await the(each('.recharts-radar-dot', 'r')).should.eql(['7', '7', '7'])
    await the(each('.recharts-radar-dot', 'fill')).should.eql(['teal', 'teal', 'teal'])
    await the(findAll('.recharts-radar-dot.mine').length).should.equal(3)
    const active = '.recharts-active-dot circle'
    await the(each(active, 'fill')).should.eql(['gold'])
    await the(each(active, 'fill-opacity')).should.eql(['0.5'])
    await the(each(active, 'r')).should.eql(['4'])
  })

  test("a radial bar's labels at a point, and its track's attributes", async function () {
    const track = { fill: 'wheat', class: 'track' }
    await render(
      <template>
        <RadialBarChart @data={{months}} @width={{200}} @height={{200}} as |c|>
          <c.RadialBar @dataKey="desktop" @background={{track}} as |bar|>
            <bar.LabelList @position="center" @dataKey="month" />
          </c.RadialBar>
        </RadialBarChart>
      </template>,
    )
    await the(each('.track', 'fill')).should.eql(['wheat', 'wheat', 'wheat'])
    await the(placed(label)).should.eql(Array(3).fill('100 100 middle 0.355em'))
    await the(findAll(label).map(text => text.textContent)).should.eql([
      'January',
      'February',
      'March',
    ])
  })

  test("a pie's own labels round the middle of the chart", async function () {
    await render(
      <template>
        <PieChart @data={{months}} @width={{200}} @height={{200}} as |c|>
          <c.Pie @dataKey="desktop" @nameKey="month" as |pie|>
            <pie.Label @value="over" @position="centerTop" />
            <pie.Label @value="under" @position="centerBottom" @fill="teal" />
            <pie.Label @position="center" />
          </c.Pie>
        </PieChart>
      </template>,
    )
    await the(placed(label)).should.eql(['100 100 middle 0.71em', '100 100 middle 0em'])
    await the(each(label, 'fill')).should.eql(['#808080', 'teal'])
  })
})
