import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { BarChart, ChartContainer, RadarChart } from '@ember-joinery/chart'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import { the } from '@ember-joinery/test-support'

const months = ['January', 'February', 'March', 'April', 'May'].map((month, index) => ({
  month,
  desktop: 100 + index,
  mobile: 80 - index,
}))

const config = { desktop: { label: 'Desktop', color: 'blue' } }

class Rows {
  @tracked data = months
}

module('Integration | components | chart regressions', function (hooks) {
  setupRenderingTest(hooks)

  test("a Bar's @maxBarSize caps its bars, over the chart's", async function () {
    await render(
      <template>
        <BarChart @data={{months}} @width={{500}} @height={{200}} @maxBarSize={{30}} as |c|>
          <c.Bar @dataKey="desktop" @maxBarSize={{12}} />
          <c.Bar @dataKey="mobile" />
        </BarChart>
      </template>,
    )
    const chart = new ChartHarness()
    const widths = (key: string) => chart.bars(key).map(bar => Math.round(bar.getBBox().width))
    await the(widths('desktop')).should.eql([12, 12, 12, 12, 12])
    await the(widths('mobile')).should.eql([30, 30, 30, 30, 30])
  })

  test("a radar chart hands the legend's @class to its content", async function () {
    await render(
      <template>
        <RadarChart @data={{months}} @width={{300}} @height={{300}} as |c|>
          <c.ChartLegend @class="mt-8" />
          <c.Radar @dataKey="desktop" />
        </RadarChart>
      </template>,
    )
    const legend = new ChartHarness().legend!
    await the(legend.element.classList.contains('mt-8')).should.be.true()
    await the(legend.element.classList.contains('jn-chart-legend')).should.be.true()
  })

  test('with fewer rows than before, the arrow keys go to the last row', async function () {
    const rows = new Rows()
    await render(
      <template>
        <ChartContainer @config={{config}} @name="bars" as |chart|><chart.BarChart
            @data={{rows.data}}
            @width={{500}}
            @height={{200}}
            as |c|
          >
            <c.ChartTooltip />
            <c.XAxis @dataKey="month" />
            <c.Bar @dataKey="desktop" />
          </chart.BarChart></ChartContainer>
        <ChartContainer @config={{config}} @name="radar" as |chart|><chart.RadarChart
            @data={{rows.data}}
            @width={{300}}
            @height={{300}}
            as |c|
          >
            <c.ChartTooltip />
            <c.PolarAngleAxis @dataKey="month" />
            <c.Radar @dataKey="desktop" />
          </chart.RadarChart></ChartContainer>
        <ChartContainer @config={{config}} @name="pie" as |chart|><chart.PieChart
            @data={{rows.data}}
            @width={{300}}
            @height={{300}}
            as |c|
          >
            <c.ChartTooltip />
            <c.Pie @dataKey="desktop" @nameKey="month" />
          </chart.PieChart></ChartContainer>
      </template>,
    )
    for (const name of ['bars', 'radar', 'pie']) {
      const shown = () => {
        const { tooltip } = new ChartHarness(name)
        return name === 'pie' ? tooltip?.names[0] : tooltip?.label
      }
      const chart = new ChartHarness(name)
      rows.data = months
      await settled()
      await chart.focus()
      for (let i = 0; i < 4; i++) await chart.press('ArrowRight')
      await the(shown()).should.equal('May')

      rows.data = months.slice(0, 2)
      await settled()
      await chart.press('ArrowLeft')
      await the(shown()).should.equal('February')
      await chart.press('ArrowLeft')
      await the(shown()).should.equal('January')
      await chart.press('ArrowLeft')
      await the(shown()).should.equal('January')
      await chart.press('ArrowRight')
      await chart.press('ArrowRight')
      await the(shown()).should.equal('February')
      await chart.blur()
    }
  })
})
