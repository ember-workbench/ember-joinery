import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import type { TOC } from '@ember/component/template-only'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  ChartContainer,
  ChartLegendContent,
  ChartTooltipContent,
  Sector,
  type ChartConfig,
  type LabelContentSignature,
  type PieLabelSignature,
  type PieShapeSignature,
} from '@ember-joinery/chart'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import { the } from '@ember-joinery/test-support'
import { PieChartHarness } from 'test-app/tests/helpers/harnesses/components/chart-pie'

// The data and config of shadcn's pie charts (registry/new-york-v4/charts/chart-pie-*).
const chartData = [
  { browser: 'chrome', visitors: 275, fill: 'var(--color-chrome)' },
  { browser: 'safari', visitors: 200, fill: 'var(--color-safari)' },
  { browser: 'firefox', visitors: 187, fill: 'var(--color-firefox)' },
  { browser: 'edge', visitors: 173, fill: 'var(--color-edge)' },
  { browser: 'other', visitors: 90, fill: 'var(--color-other)' },
]

const chartConfig = {
  visitors: { label: 'Visitors' },
  chrome: { label: 'Chrome', color: 'var(--chart-1)' },
  safari: { label: 'Safari', color: 'var(--chart-2)' },
  firefox: { label: 'Firefox', color: 'var(--chart-3)' },
  edge: { label: 'Edge', color: 'var(--chart-4)' },
  other: { label: 'Other', color: 'var(--chart-5)' },
} satisfies ChartConfig

const size = 'width: 250px; height: 250px'
const flat = (d: string | null) => (d ?? '').replace(/\s+/g, ' ')

// What recharts 3.8 draws for the same pies at 250 × 250 (dumped from the parity app), so these
// tests hold Joinery's geometry to recharts'.
const RECHARTS = {
  pie: [
    'M 221,125 A 96,96,0, 0,0, 96.8891,33.208 L 125,125 Z',
    'M 96.8891,33.208 A 96,96,0, 0,0, 29.3458,133.1413 L 125,125 Z',
    'M 29.3458,133.1413 A 96,96,0, 0,0, 104.4561,218.7761 L 125,125 Z',
    'M 104.4561,218.7761 A 96,96,0, 0,0, 203.6125,180.1005 L 125,125 Z',
    'M 203.6125,180.1005 A 96,96,0, 0,0, 221,125.0002 L 125,125 Z',
  ],
  donutFirst: 'M 221,125 A 96,96,0, 0,0, 96.8891,33.208 L 107.4307,67.63 A 60,60,0, 0,1, 185,125 Z',
  donutActiveFirst:
    'M 231,125 A 106,106,0, 0,0, 93.9608,23.6463 L 107.4307,67.63 A 60,60,0, 0,1, 185,125 Z',
  stackedInnerFirst: 'M 185,125 A 60,60,0, 0,0, 154.7054,72.8695 L 125,125 Z',
  stackedOuterFirst:
    'M 215,125 A 90,90,0, 0,0, 193.944,67.1491 L 178.6231,80.0049 A 70,70,0, 0,1, 195,125 Z',
  labelLine: 'M182.085,47.816L193.977,31.736',
}

const ACTIVE_INDEX = 0
const grow = (index: number, outerRadius: number) =>
  index === ACTIVE_INDEX ? outerRadius + 10 : outerRadius

const ActiveShape: TOC<PieShapeSignature> = <template>
  <Sector @props={{@props}} @outerRadius={{grow @index @props.outerRadius}} />
</template>

const Total: TOC<LabelContentSignature> = <template>
  <text x={{@viewBox.cx}} y={{@viewBox.cy}} text-anchor="middle" dominant-baseline="middle">
    <tspan x={{@viewBox.cx}} y={{@viewBox.cy}} data-test-total>925</tspan>
  </text>
</template>

const VisitorsLabel: TOC<PieLabelSignature> = <template>
  <text
    x={{@props.x}}
    y={{@props.y}}
    text-anchor={{@props.textAnchor}}
    fill="var(--foreground)"
    data-test-custom-label
  >{{@props.payload.visitors}}</text>
</template>

class LabelState {
  @tracked visitors = 186
}

const shown = (value: unknown) => String(value)

const VisitorsValue: TOC<LabelContentSignature> = <template>
  <text x={{@viewBox.cx}} y={{@viewBox.cy}} data-test-visitors>{{shown @value}}</text>
</template>

const browserLabel = (value: string) => chartConfig[value as keyof typeof chartConfig]?.label

module('Integration | components | chart | pie', function (hooks) {
  setupRenderingTest(hooks)

  test("a pie chart draws recharts' sectors, each in its row's fill", async function () {
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} @name="pie" style={{size}} as |chart|>
          <chart.PieChart as |c|>
            <c.Pie @data={{chartData}} @dataKey="visitors" @nameKey="browser" />
          </chart.PieChart>
        </ChartContainer>
      </template>,
    )
    const chart = new ChartHarness('pie')
    await chart.read('isPie').should.be.true()
    await chart.read('width').should.equal(250)
    // a 5px margin
    await chart.read('plot').should.eql({ x: 5, y: 5, width: 240, height: 240 })
    const pie = chart.seriesFor('visitors')
    await the(pie.type).should.equal('pie')
    await chart.classesOf(pie.element).should.include('recharts-pie')
    await chart.classesOf(pie.element).should.include('recharts-layer')
    const sectors = chart.sectors('visitors')
    await the(sectors.map(sector => flat(sector.getAttribute('d')))).should.eql(RECHARTS.pie)
    await chart
      .read('sectorNames', 'visitors')
      .should.eql(['chrome', 'safari', 'firefox', 'edge', 'other'])
    // each row's fill
    await the(sectors.map(sector => sector.getAttribute('fill'))).should.eql(
      chartData.map(row => row.fill),
    )
    const sector = sectors[0]!
    await chart.classesOf(sector).should.include('recharts-sector')
    await chart.attributeOf(sector, 'stroke').should.equal('#fff')
    await chart.classesOf(sector.parentElement).should.include('recharts-shape')
    await chart.classesOf(sector.parentElement!.parentElement).should.include('recharts-pie-sector')
    // the chart's CSS makes the white stroke transparent
    await chart.styleOf(sector, 'stroke').should.equal('rgba(0, 0, 0, 0)')
    // the config's colour reaches the sector through --color-chrome
    await chart.styleOf(sector, 'fill').should.not.equal('rgb(0, 0, 0)')
    // each sector's middle, where the tooltip points
    await the(pie.points.map(point => [Math.round(point.x), Math.round(point.y)])).should.eql([
      [154, 86],
      [85, 98],
      [89, 157],
      [142, 170],
      [171, 139],
    ])
    await a11yAudit()
  })

  test('a donut, a label in its hole, and a shape that grows the first sector', async function () {
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} style={{size}} as |chart|>
          <chart.PieChart as |c|>
            <c.Pie
              @data={{chartData}}
              @dataKey="visitors"
              @nameKey="browser"
              @innerRadius={{60}}
              @strokeWidth={{5}}
              as |pie|
            >
              <pie.Label @content={{Total}} />
            </c.Pie>
          </chart.PieChart>
        </ChartContainer>
        <ChartContainer @config={{chartConfig}} style={{size}} as |chart|>
          <chart.PieChart as |c|>
            <c.Pie
              @data={{chartData}}
              @dataKey="visitors"
              @nameKey="browser"
              @innerRadius={{60}}
              @strokeWidth={{5}}
              @shape={{ActiveShape}}
            />
          </chart.PieChart>
        </ChartContainer>
      </template>,
    )
    const [donut, active] = PieChartHarness.findAll()
    const first = donut!.sectors('visitors')[0]!
    // a ring
    await the(flat(first.getAttribute('d'))).should.equal(RECHARTS.donutFirst)
    await donut!.attributeOf(first, 'stroke-width').should.equal('5')
    await donut!.textOf('total').should.equal('925')
    await donut!.attributeOf('total', 'x').should.equal('125')
    await donut!.attributeOf('total', 'y').should.equal('125')
    // the label draws inside the pie, after its sectors
    await the(donut!.seriesFor('visitors').element.contains(donut!.total)).should.be.true()
    const shapes = active!.sectors('visitors')
    // the shape grows the first sector by 10px
    await the(flat(shapes[0]!.getAttribute('d'))).should.equal(RECHARTS.donutActiveFirst)
    await the(flat(shapes[1]!.getAttribute('d'))).should.equal(
      flat(donut!.sectors('visitors')[1]!.getAttribute('d')),
    )
    await active!.attributeOf(shapes[0]!, 'fill').should.equal('var(--color-chrome)')
    await active!.attributeOf(shapes[0]!, 'stroke-width').should.equal('5')
    await a11yAudit()
  })

  test('labels past the sectors, with lines, a custom label, and a label list', async function () {
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} @name="labels" style={{size}} as |chart|>
          <chart.PieChart as |c|>
            <c.Pie @data={{chartData}} @dataKey="visitors" @label={{true}} @nameKey="browser" />
          </chart.PieChart>
        </ChartContainer>
        <ChartContainer @config={{chartConfig}} @name="custom" style={{size}} as |chart|>
          <chart.PieChart as |c|>
            <c.Pie
              @data={{chartData}}
              @dataKey="visitors"
              @labelLine={{false}}
              @label={{VisitorsLabel}}
              @nameKey="browser"
            />
          </chart.PieChart>
        </ChartContainer>
        <ChartContainer @config={{chartConfig}} @name="list" style={{size}} as |chart|>
          <chart.PieChart as |c|>
            <c.Pie @data={{chartData}} @dataKey="visitors" as |pie|>
              <pie.LabelList
                @dataKey="browser"
                @class="fill-background"
                @stroke="none"
                @fontSize={{12}}
                @formatter={{browserLabel}}
              />
            </c.Pie>
          </chart.PieChart>
        </ChartContainer>
      </template>,
    )
    const labels = new PieChartHarness('labels')
    await labels.read('labels', 'visitors').should.eql(['275', '200', '187', '173', '90'])
    const chrome = labels.labelLines('visitors')[0]!
    // recharts' label line
    await labels.attributeOf(chrome, 'd').should.equal(RECHARTS.labelLine)
    await labels.classesOf(chrome).should.include('recharts-pie-label-line')
    await labels.attributeOf(chrome, 'stroke').should.equal('var(--color-chrome)')
    const texts = labels.labelTexts
    await the(Number(texts[0]!.getAttribute('x')).toFixed(3)).should.equal('193.977')
    await the(Number(texts[0]!.getAttribute('y')).toFixed(3)).should.equal('31.736')
    await labels.attributeOf(texts[0]!, 'text-anchor').should.equal('start')
    await labels.attributeOf(texts[0]!, 'fill').should.equal('var(--color-chrome)')
    // anchored away from the centre
    await labels.attributeOf(texts[1]!, 'text-anchor').should.equal('end')

    const custom = new PieChartHarness('custom')
    // @labelLine={{false}}
    await custom.read('labelLines', 'visitors').should.have.length(0)
    const customLabels = custom.customLabels
    // the component draws each label from its row
    await the(customLabels.map(label => label.textContent)).should.eql([
      '275',
      '200',
      '187',
      '173',
      '90',
    ])
    await custom.attributeOf(customLabels[0]!, 'x').should.equal(texts[0]!.getAttribute('x')!)

    const list = new PieChartHarness('list')
    await list
      .read('labels', 'visitors')
      .should.eql(['Chrome', 'Safari', 'Firefox', 'Edge', 'Other'])
    const first = list.labelListTexts[0]!
    await list.classesOf(first).should.include('recharts-text')
    await list.classesOf(first).should.include('fill-background')
    await list.attributeOf(first, 'stroke').should.equal('none')
    await list.attributeOf(first, 'font-size').should.equal('12')
    // the ring’s middle
    await the(Number(first.getAttribute('x')).toFixed(3)).should.equal('153.542')
    await the(Number(first.getAttribute('y')).toFixed(3)).should.equal('86.408')
    await list.attributeOf(list.tspanOf(first), 'dy').should.equal('0.355em')
    // no nameKey
    await list.read('sectorNames', 'visitors').should.eql(['0', '1', '2', '3', '4'])
    await a11yAudit()
  })

  test('the tooltip shows the sector under the pointer, beside its middle', async function () {
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} style={{size}} as |chart|>
          <chart.PieChart as |c|>
            <c.ChartTooltip
              @cursor={{false}}
              @content={{component ChartTooltipContent hideLabel=true}}
            />
            <c.Pie @data={{chartData}} @dataKey="visitors" @nameKey="browser" />
          </chart.PieChart>
        </ChartContainer>
      </template>,
    )
    const chart = new PieChartHarness()
    await chart.read('isTooltipVisible').should.be.false()
    await chart.hover(0)
    await chart.read('isTooltipVisible').should.be.true()
    await the(chart.tooltip!.names).should.eql(['Chrome'])
    await the(chart.tooltip!.entryValues).should.eql(['275'])
    // hideLabel
    await the(chart.tooltip!.label).should.be.null()
    const chrome = chart.sectors('visitors')[0]!
    // the sector is active
    await chart.classesOf(chrome.parentElement).should.include('recharts-active-shape')
    const box = chart.tooltipBox
    // recharts puts it 10px beside the sector's middle (153.54, 86.41): to its left, here, as it
    // wouldn't fit to its right.
    const position = chart.tooltipPosition!
    await the(Math.round((position.x + box.offsetWidth + 10) * 100) / 100).should.equal(153.54)
    await the(Math.round(position.y * 100) / 100).should.equal(96.41)
    await chart.hover(3)
    await the(chart.tooltip!.names).should.eql(['Edge'])
    const indicator = chart.tooltip!.items[0]!.indicator!
    // the indicator takes the sector's fill
    await chart.attributeOf(indicator, 'style').should.include('var(--color-edge)')
    await chart.unhover()
    await chart.read('isTooltipVisible').should.be.false()
    await chart.classesOf(chrome.parentElement).should.include('recharts-shape')
    await a11yAudit()
  })

  test('the keyboard steps through the sectors (the accessibility layer)', async function () {
    const desktop = [
      { month: 'january', desktop: 186, fill: 'var(--color-january)' },
      { month: 'february', desktop: 305, fill: 'var(--color-february)' },
    ]
    const mobile = [
      { month: 'january', mobile: 80, fill: 'var(--color-january)' },
      { month: 'february', mobile: 200, fill: 'var(--color-february)' },
    ]
    const config = {
      january: { label: 'January', color: 'var(--chart-1)' },
      february: { label: 'February', color: 'var(--chart-2)' },
    } satisfies ChartConfig
    await render(
      <template>
        <ChartContainer @config={{config}} style={{size}} as |chart|>
          <chart.PieChart as |c|>
            <c.ChartTooltip
              @content={{component ChartTooltipContent nameKey="month" hideLabel=true}}
            />
            <c.Pie @data={{desktop}} @dataKey="desktop" @outerRadius={{60}} />
            <c.Pie @data={{mobile}} @dataKey="mobile" @innerRadius={{70}} @outerRadius={{90}} />
          </chart.PieChart>
        </ChartContainer>
      </template>,
    )
    const chart = new ChartHarness()
    await chart.attributeOf('surface', 'role').should.equal('application')
    await chart.attributeOf('surface', 'tabindex').should.equal('0')
    await chart.focus()
    // focus shows the first sector
    await the(chart.tooltip!.names).should.eql(['January'])
    await the(chart.tooltip!.entryValues).should.eql(['186'])
    await chart.press('ArrowRight')
    await the(chart.tooltip!.entryValues).should.eql(['305'])
    await chart.press('ArrowRight')
    // on to the next pie's first sector
    await the(chart.tooltip!.entryValues).should.eql(['80'])
    await chart.press('ArrowRight')
    await chart.press('ArrowRight')
    // stops at the last sector
    await the(chart.tooltip!.entryValues).should.eql(['200'])
    await chart.press('ArrowLeft')
    await the(chart.tooltip!.entryValues).should.eql(['80'])
    await chart.press('Enter')
    // Enter hides it
    await chart.read('isTooltipVisible').should.be.false()
    await chart.press('Enter')
    // and shows it again
    await chart.read('isTooltipVisible').should.be.true()
    await chart.blur()
    // leaving the chart hides it
    await chart.read('isTooltipVisible').should.be.false()
    await chart.hover(1, 'mobile')
    // the pointer finds the outer pie's sector
    await the(chart.tooltip!.entryValues).should.eql(['200'])
    await a11yAudit()
  })

  test('stacked pies, as recharts lays them out', async function () {
    const desktop = [
      { month: 'january', desktop: 186 },
      { month: 'february', desktop: 305 },
      { month: 'march', desktop: 237 },
      { month: 'april', desktop: 173 },
      { month: 'may', desktop: 209 },
    ]
    const mobile = [
      { month: 'january', mobile: 80 },
      { month: 'february', mobile: 200 },
      { month: 'march', mobile: 120 },
      { month: 'april', mobile: 190 },
      { month: 'may', mobile: 130 },
    ]
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} style={{size}} as |chart|>
          <chart.PieChart as |c|>
            <c.Pie @data={{desktop}} @dataKey="desktop" @outerRadius={{60}} />
            <c.Pie @data={{mobile}} @dataKey="mobile" @innerRadius={{70}} @outerRadius={{90}} />
          </chart.PieChart>
        </ChartContainer>
      </template>,
    )
    const chart = new ChartHarness()
    await the(chart.series.map(series => series.key)).should.eql(['desktop', 'mobile'])
    await the(flat(chart.sectors('desktop')[0]!.getAttribute('d'))).should.equal(
      RECHARTS.stackedInnerFirst,
    )
    await the(flat(chart.sectors('mobile')[0]!.getAttribute('d'))).should.equal(
      RECHARTS.stackedOuterFirst,
    )
    // the pie's default fill
    await chart.attributeOf(chart.sectors('mobile')[0]!, 'fill').should.equal('#808080')
    await a11yAudit()
  })

  test('a legend names each sector, and takes its height from the pie', async function () {
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} style="width: 300px; height: 300px" as |chart|>
          <chart.PieChart as |c|>
            <c.Pie @data={{chartData}} @dataKey="visitors" />
            <c.ChartLegend
              @content={{component ChartLegendContent nameKey="browser"}}
              @class="-translate-y-2 flex-wrap gap-2"
            />
          </chart.PieChart>
        </ChartContainer>
      </template>,
    )
    const chart = new PieChartHarness()
    const legend = chart.legend!
    // each row, by its browser's config label, in the rows' order (their names are all the data key)
    await legend.read('labels').should.eql(['Chrome', 'Safari', 'Firefox', 'Edge', 'Other'])
    // each swatch in its row's fill
    await legend.attributeOf(legend.items[0]!.swatch, 'style').should.include('var(--color-chrome)')
    // the legend's @class reaches its content
    await legend.classesOf().should.include('flex-wrap')
    const legendHeight = chart.legendBox.offsetHeight
    await the(legendHeight).should.be.above(0)
    // the legend takes its height
    await the(chart.plot.height).should.equal(290 - legendHeight)
    await a11yAudit()
  })

  test('a Cell gives a sector its fill', async function () {
    const rows = [
      { name: 'a', value: 1 },
      { name: 'b', value: 3 },
    ]
    const fills = ['red', 'blue']
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} style={{size}} as |chart|>
          <chart.PieChart @data={{rows}} as |c|>
            <c.ChartTooltip
              @defaultIndex={{0}}
              @content={{component ChartTooltipContent hideLabel=true}}
            />
            <c.ChartLegend />
            <c.Pie as |pie|>
              {{#each fills as |fill|}}
                <pie.Cell @fill={{fill}} />
              {{/each}}
              <pie.Label @value="Total" @position="center" @class="fill-foreground" />
            </c.Pie>
          </chart.PieChart>
        </ChartContainer>
      </template>,
    )
    const chart = new PieChartHarness()
    // recharts' defaults: the value key `value`, the name key `name`
    await the(chart.sectors('value').map(sector => sector.getAttribute('fill'))).should.eql([
      'red',
      'blue',
    ])
    // the chart's @data
    await chart.read('sectorNames', 'value').should.eql(['a', 'b'])
    await chart.attributeOf(chart.legend!.items[0]!.swatch, 'style').should.include('red')
    // @defaultIndex shows the first sector
    await the(chart.tooltip!.entryValues).should.eql(['1'])
    await chart.textOf('centreText').should.equal('Total')
    await chart.classesOf('centreText').should.include('fill-foreground')
    await chart.attributeOf('centreText', 'text-anchor').should.equal('middle')
    // a Label's @value, centred
    await the(Number(chart.centreText!.getAttribute('x'))).should.equal(chart.width / 2)
    await chart.hover(1)
    await chart.attributeOf(chart.tooltip!.items[0]!.indicator, 'style').should.include('blue')
    await a11yAudit()
  })

  test('a Label follows its @value, drawn by @content or as text', async function () {
    const state = new LabelState()
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} style={{size}} as |chart|>
          <chart.PieChart as |c|>
            <c.Pie
              @data={{chartData}}
              @dataKey="visitors"
              @nameKey="browser"
              @innerRadius={{60}}
              as |pie|
            >
              <pie.Label @value={{state.visitors}} @content={{VisitorsValue}} />
              <pie.Label @value={{state.visitors}} @class="fill-foreground" />
            </c.Pie>
          </chart.PieChart>
        </ChartContainer>
      </template>,
    )
    const chart = new PieChartHarness()
    await chart.textOf('drawnValue').should.equal('186')
    await chart.textOf('centreText').should.equal('186')

    state.visitors = 237
    await rerender()
    // the content is handed the label's new @value
    await chart.textOf('drawnValue').should.equal('237')
    // the text shows it
    await chart.textOf('centreText').should.equal('237')
    await a11yAudit()
  })

  test('a pie draws the same right to left; its tooltip and legend take the direction (RTL)', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div dir="rtl">
            <ChartContainer @config={{chartConfig}} style={{size}} as |chart|>
              <chart.PieChart as |c|>
                <c.ChartTooltip @content={{component ChartTooltipContent hideLabel=true}} />
                <c.ChartLegend @content={{component ChartLegendContent nameKey="browser"}} />
                <c.Pie @data={{chartData}} @dataKey="visitors" @nameKey="browser" />
              </chart.PieChart>
            </ChartContainer>
          </div>
        </DirectionProvider>
      </template>,
    )
    const chart = new ChartHarness()
    const [chrome] = chart.sectors('visitors')
    // sectors still run counter-clockwise from 3 o’clock, as in recharts
    await the(flat(chrome!.getAttribute('d'))).should.match(/^M /)
    const items = chart.legend!.items
    const second = await chart.boxOf(items[1]!.swatch)
    // the legend reads right to left
    await the((await chart.boxOf(items[0]!.swatch)).left).should.be.above(second.left)
    await chart.hover(0)
    await the(chart.tooltip!.names).should.eql(['Chrome'])
    await a11yAudit()
  })

  test('without the accessibility layer the chart takes no focus', async function () {
    await render(
      <template>
        <ChartContainer @config={{chartConfig}} style={{size}} as |chart|>
          <chart.PieChart @accessibilityLayer={{false}} as |c|>
            <c.Pie @data={{chartData}} @dataKey="visitors" />
          </chart.PieChart>
        </ChartContainer>
      </template>,
    )
    const chart = new ChartHarness()
    await chart.attributeOf('surface', 'role').should.be.null()
    await chart.attributeOf('surface', 'tabindex').should.be.null()
    await a11yAudit()
  })
})
