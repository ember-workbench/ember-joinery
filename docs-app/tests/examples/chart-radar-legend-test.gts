import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { PolarChartHarness } from '@ember-joinery/chart/test-support'
import ChartRadarLegend from 'docs-app/examples/chart-radar-legend'

module('Example | chart-radar-legend', function (hooks) {
  setupRenderingTest(hooks)

  test('two radars and their legend', async function () {
    await render(<template><ChartRadarLegend /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Radar Chart - Legend')
    await card.read('description').should.equal('Showing total visitors for the last 6 months')
    const chart = card.find(PolarChartHarness)
    await the(chart.legend?.labels).should.eql(['Desktop', 'Mobile'])
    await chart.legend!.classesOf().should.include('mt-8')
    await the(chart.series.map(series => series.key)).should.eql(['desktop', 'mobile'])
    await a11yAudit()
  })
})
