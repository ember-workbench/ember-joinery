import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { PolarChartHarness } from '@ember-joinery/chart/test-support'
import ChartRadarGridCircle from 'docs-app/examples/chart-radar-grid-circle'

module('Example | chart-radar-grid-circle', function (hooks) {
  setupRenderingTest(hooks)

  test('round rings, with dots', async function () {
    await render(<template><ChartRadarGridCircle /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Radar Chart - Grid Circle')
    await card.read('description').should.equal('Showing total visitors for the last 6 months')
    const chart = card.find(PolarChartHarness)
    await the(chart.polarGrid?.type).should.equal('circle')
    // a spoke per month
    await the(chart.polarGrid?.spokes).should.have.length(6)
    await chart.read('dots', 'desktop').should.have.length(6)
    await chart.hover(2)
    // hideLabel
    await the(chart.tooltip?.label).should.be.null()
    await the(chart.tooltip?.entryValues).should.eql(['237'])
    await a11yAudit()
  })
})
