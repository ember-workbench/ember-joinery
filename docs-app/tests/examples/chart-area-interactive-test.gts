import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, SelectHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartAreaInteractive from 'docs-app/examples/chart-area-interactive'

module('Example | chart-area-interactive', function (hooks) {
  setupRenderingTest(hooks)

  test('stacked areas over three months, and a select of the time range', async function () {
    await render(<template><ChartAreaInteractive /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Area Chart - Interactive')
    await card.read('description').should.equal('Showing total visitors for the last 3 months')
    const chart = card.find(ChartHarness)
    const range = card.find(SelectHarness)
    await range.read('label').should.equal('Select a value')
    await range.read('value').should.equal('90d')

    const mobile = chart.seriesFor('mobile')
    const desktop = chart.seriesFor('desktop')
    // April to June
    await the(mobile.points).should.have.length(91)
    await the(mobile.fill).should.equal('url(#fillMobile)')
    await the(desktop.stroke).should.equal('var(--color-desktop)')
    // desktop sits on mobile in each row
    await the(mobile.points.every((point, i) => desktop.points[i]!.y <= point.y)).should.be.true()
    await chart.legend!.read('labels').should.eql(['Desktop', 'Mobile'])
    // minTickGap={{32}} drops the ticks that would crowd
    await the(chart.xTicks.length < 91).should.be.true()

    await chart.hover(90)
    await chart.tooltip!.read('label').should.equal('Jun 30')
    await chart.tooltip!.read('names').should.eql(['Desktop', 'Mobile'])
    await chart.tooltip!.read('indicator').should.equal('dot')
    await chart.unhover()
    await a11yAudit()

    await range.open()
    await range.read('optionTexts').should.eql(['Last 3 months', 'Last 30 days', 'Last 7 days'])
    await range.select('30d')
    await range.read('valueText').should.equal('Last 30 days')
    // the last 30 days
    await the(chart.seriesFor('mobile').points).should.have.length(31)
    await range.open()
    await range.select('7d')
    // the last 7 days
    await the(chart.seriesFor('mobile').points).should.have.length(8)
    await a11yAudit()
  })
})
