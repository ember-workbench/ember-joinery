import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { modifier } from 'ember-modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TrendingUp } from 'lucide'
import {
  ChartContainer,
  ChartLegendContent,
  ChartTooltipContent,
  type ChartConfig,
} from '@ember-joinery/chart'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import { the } from '@ember-joinery/test-support'
import { LegendHarness } from 'test-app/tests/helpers/harnesses/components/chart-series'

// The data of shadcn's bar and pie chart examples.
const chartData = [
  { month: 'January', desktop: 186, mobile: 80 },
  { month: 'February', desktop: 305, mobile: 200 },
  { month: 'March', desktop: 237, mobile: 120 },
]

const browsers = [
  { browser: 'chrome', visitors: 275, fill: 'var(--color-chrome)' },
  { browser: 'safari', visitors: 200, fill: 'var(--color-safari)' },
]

const red = { light: '#ff0000', dark: '#0000ff' }
const green = { light: '#00ff00', dark: '#ffff00' }

/** The value of `--color-<key>` where the element is, when the render puts it in the page. */
function probe(colors: string[], key: string) {
  return modifier((element: Element) => {
    colors.push(getComputedStyle(element).getPropertyValue(`--color-${key}`).trim())
  })
}

module('Integration | components | chart series', function (hooks) {
  setupRenderingTest(hooks)

  test('chart.Series gives the config: the colours in the first render, the labels in the tooltip and the legend', async function () {
    const colors: string[] = []
    const record = probe(colors, 'desktop')
    await render(
      <template>
        <ChartContainer style="width: 400px" as |chart|>
          <chart.Series @key="desktop" @label="Desktop" @color="#2563eb" />
          <chart.Series @key="mobile" @label="Mobile" @color="#60a5fa" />
          <chart.BarChart @data={{chartData}} as |c|>
            <c.ChartTooltip @content={{component ChartTooltipContent}} />
            <c.ChartLegend @content={{component ChartLegendContent}} />
            <c.Bar @dataKey="desktop" @fill="var(--color-desktop)" />
            <c.Bar @dataKey="mobile" @fill="var(--color-mobile)" />
          </chart.BarChart>
          <span {{record}}></span>
        </ChartContainer>
      </template>,
    )
    const chart = new ChartHarness()
    // the colour is there when the first render ends
    await the(colors).should.eql(['#2563eb'])
    await chart.read('color', 'desktop').should.equal('#2563eb')
    await chart.read('color', 'mobile').should.equal('#60a5fa')
    await the(chart.legend?.labels).should.eql(['Desktop', 'Mobile'])
    await chart.hover(1)
    await the(chart.tooltip?.names).should.eql(['Desktop', 'Mobile'])
    await chart.unhover()
    await a11yAudit()
  })

  test('chart.Series renders no DOM, and the colour style follows the block', async function () {
    await render(
      <template>
        <ChartContainer @name="series" style="width: 300px" as |chart|>
          <chart.Series @key="desktop" @label="Desktop" @color="#2563eb" />
          <chart.BarChart @data={{chartData}} as |c|>
            <c.Bar @dataKey="desktop" @fill="var(--color-desktop)" />
          </chart.BarChart>
        </ChartContainer>
      </template>,
    )
    const chart = new ChartHarness('series')
    const elements = [...chart.element.children]
    // recharts' wrapper, then the colour style
    await the(elements.map(element => element.tagName)).should.eql(['DIV', 'STYLE'])
    await a11yAudit()
  })

  test('a declaration replaces the @config entry of its key', async function () {
    const config = {
      desktop: { label: 'Desktop', color: '#ff0000', icon: TrendingUp },
      mobile: { label: 'Mobile', color: '#00ff00' },
    } satisfies ChartConfig
    await render(
      <template>
        <ChartContainer @config={{config}} style="width: 400px" as |chart|>
          <chart.Series @key="desktop" @label="Computer" @color="#0000ff" />
          <chart.BarChart @data={{chartData}} as |c|>
            <c.ChartLegend @content={{component ChartLegendContent}} />
            <c.Bar @dataKey="desktop" @fill="var(--color-desktop)" />
            <c.Bar @dataKey="mobile" @fill="var(--color-mobile)" />
          </chart.BarChart>
        </ChartContainer>
      </template>,
    )
    const chart = new ChartHarness()
    // the colour of the declaration
    await chart.read('color', 'desktop').should.equal('#0000ff')
    // the colour of @config
    await chart.read('color', 'mobile').should.equal('#00ff00')
    const legend = chart.legend!
    await legend.read('labels').should.eql(['Computer', 'Mobile'])
    // the whole entry is replaced: the icon of @config is gone
    await the(legend.items[0]!.swatch).should.not.be.null()
    await a11yAudit()
  })

  test('a declaration with an @icon puts the icon in place of the legend swatch', async function () {
    await render(
      <template>
        <ChartContainer style="width: 400px" as |chart|>
          <chart.Series
            @key="desktop"
            @label="Desktop"
            @color="var(--chart-1)"
            @icon={{TrendingUp}}
          />
          <chart.BarChart @data={{chartData}} as |c|>
            <c.ChartLegend @content={{component ChartLegendContent}} />
            <c.Bar @dataKey="desktop" @fill="var(--color-desktop)" />
          </chart.BarChart>
        </ChartContainer>
      </template>,
    )
    const legend = new LegendHarness()
    // an icon in place of the swatch
    await the(legend.items[0]!.swatch).should.be.null()
    await legend.locate('icon').should.not.be.absent()
    await a11yAudit()
  })

  test('a declaration that the block adds, changes or removes later changes the config', async function () {
    class State {
      @tracked showMobile = false
      @tracked desktopLabel = 'Desktop'
      @tracked desktopColor = '#ff0000'
    }
    const state = new State()
    await render(
      <template>
        <ChartContainer style="width: 400px" as |chart|>
          <chart.Series
            @key="desktop"
            @label={{state.desktopLabel}}
            @color={{state.desktopColor}}
          />
          {{#if state.showMobile}}
            <chart.Series @key="mobile" @label="Mobile" @color="#00ff00" />
          {{/if}}
          <chart.BarChart @data={{chartData}} as |c|>
            <c.ChartLegend @content={{component ChartLegendContent}} />
            <c.Bar @dataKey="desktop" @fill="var(--color-desktop)" />
            <c.Bar @dataKey="mobile" @fill="var(--color-mobile)" />
          </chart.BarChart>
        </ChartContainer>
      </template>,
    )
    const chart = new ChartHarness()
    // no config entry for mobile: no label
    await the(chart.legend?.labels).should.eql(['Desktop', ''])
    await chart.read('color', 'mobile').should.equal('')

    state.showMobile = true
    await rerender()
    await the(chart.legend?.labels).should.eql(['Desktop', 'Mobile'])
    await chart.read('color', 'mobile').should.equal('#00ff00')

    state.desktopLabel = 'Computer'
    state.desktopColor = '#0000ff'
    await rerender()
    await the(chart.legend?.labels).should.eql(['Computer', 'Mobile'])
    await chart.read('color', 'desktop').should.equal('#0000ff')

    state.showMobile = false
    await rerender()
    await the(chart.legend?.labels).should.eql(['Computer', ''])
    await chart.read('color', 'mobile').should.equal('')
    await a11yAudit()
  })

  test('pie categories with @theme colours take the dark colour in the dark theme', async function () {
    class Theme {
      @tracked dark = false
    }
    const theme = new Theme()
    await render(
      <template>
        <div class={{if theme.dark "dark"}}>
          <ChartContainer style="width: 250px; height: 250px" as |chart|>
            <chart.Series @key="visitors" @label="Visitors" />
            <chart.Series @key="chrome" @label="Chrome" @theme={{red}} />
            <chart.Series @key="safari" @label="Safari" @theme={{green}} />
            <chart.PieChart as |c|>
              <c.Pie @data={{browsers}} @dataKey="visitors" @nameKey="browser" />
              <c.ChartLegend @content={{component ChartLegendContent nameKey="browser"}} />
            </chart.PieChart>
          </ChartContainer>
        </div>
      </template>,
    )
    const chart = new ChartHarness()
    const fills = () => chart.sectors('visitors').map(sector => getComputedStyle(sector).fill)
    const swatches = () =>
      chart.legend!.items.map(item => getComputedStyle(item.swatch!).backgroundColor)
    // the labels of the categories
    await the(chart.legend!.labels).should.eql(['Chrome', 'Safari'])
    // the light colours
    await the(fills()).should.eql(['rgb(255, 0, 0)', 'rgb(0, 255, 0)'])
    await the(swatches()).should.eql(['rgb(255, 0, 0)', 'rgb(0, 255, 0)'])

    theme.dark = true
    await rerender()
    // the dark colours
    await the(fills()).should.eql(['rgb(0, 0, 255)', 'rgb(255, 255, 0)'])
    await the(swatches()).should.eql(['rgb(0, 0, 255)', 'rgb(255, 255, 0)'])

    theme.dark = false
    await rerender()
    await a11yAudit()
  })

  test('a chart with @config and no declaration renders as before', async function () {
    const config = {
      desktop: { label: 'Desktop', color: '#2563eb' },
    } satisfies ChartConfig
    await render(
      <template>
        <ChartContainer @config={{config}} style="width: 300px" as |chart|>
          <chart.BarChart @data={{chartData}} as |c|>
            <c.ChartLegend @content={{component ChartLegendContent}} />
            <c.Bar @dataKey="desktop" @fill="var(--color-desktop)" />
          </chart.BarChart>
        </ChartContainer>
      </template>,
    )
    const chart = new ChartHarness()
    await chart.read('color', 'desktop').should.equal('#2563eb')
    await the(chart.legend?.labels).should.eql(['Desktop'])
    await a11yAudit()
  })
})
