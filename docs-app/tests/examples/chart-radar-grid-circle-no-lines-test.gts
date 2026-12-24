import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { PolarChartHarness } from '@ember-joinery/chart/test-support'
import ChartRadarGridCircleNoLines from 'docs-app/examples/chart-radar-grid-circle-no-lines'

module('Example | chart-radar-grid-circle-no-lines', function (hooks) {
  setupRenderingTest(hooks)

  test('round rings without spokes', async function () {
    await render(<template><ChartRadarGridCircleNoLines /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Radar Chart - Grid Circle - No lines')
    await card.read('description').should.equal('Showing total visitors for the last 6 months')
    const chart = card.find(PolarChartHarness)
    await the(chart.polarGrid?.type).should.equal('circle')
    // radialLines={{false}}
    await the(chart.polarGrid?.spokes).should.eql([])
    await chart.read('dots', 'desktop').should.have.length(6)
    await a11yAudit()
  })
})
