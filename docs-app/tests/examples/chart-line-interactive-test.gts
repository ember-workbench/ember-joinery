import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartLineInteractive from 'docs-app/examples/chart-line-interactive'
import { ViewsCard } from 'docs-app/tests/helpers/harnesses/examples/chart-line-interactive'

module('Example | chart-line-interactive', function (hooks) {
  setupRenderingTest(hooks)

  test('the buttons switch the line between desktop and mobile', async function () {
    await render(<template><ChartLineInteractive /></template>)
    const card = new ViewsCard()
    await card.read('title').should.equal('Line Chart - Interactive')
    const chart = card.find(ChartHarness)
    await card.textOf('desktop').should.equal('Desktop 24,828')
    await card.textOf('mobile').should.equal('Mobile 25,010')
    await card.attributeOf('desktop', 'data-active').should.equal('true')
    await the(chart.series[0]!.key).should.equal('desktop')

    await card.locate(card.mobile!).click()
    await card.attributeOf('mobile', 'data-active').should.equal('true')
    await card.attributeOf('desktop', 'data-active').should.equal('false')
    // the chart shows mobile
    await the(chart.series[0]!.key).should.equal('mobile')
    await the(chart.series[0]!.stroke).should.equal('var(--color-mobile)')
    // minTickGap={{32}} drops the ticks that would crowd
    await the(chart.xTicks.length < 91).should.be.true()

    await chart.hover(0)
    // nameKey="views"
    await chart.tooltip!.read('names').should.eql(['Page Views'])
    // labelFormatter adds the year
    await the(chart.tooltip!.label!.endsWith('2024')).should.be.true()
    await a11yAudit()
  })
})
