import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness } from '@ember-joinery/test-support'
import { PolarChartHarness } from '@ember-joinery/chart/test-support'
import ChartRadarGridNone from 'docs-app/examples/chart-radar-grid-none'

module('Example | chart-radar-grid-none', function (hooks) {
  setupRenderingTest(hooks)

  test('no grid', async function () {
    await render(<template><ChartRadarGridNone /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Radar Chart - Grid None')
    await card.read('description').should.equal('Showing total visitors for the last 6 months')
    const chart = card.find(PolarChartHarness)
    await chart.read('polarGrid').should.be.null()
    await chart
      .read('angleTicks')
      .should.eql(['January', 'February', 'March', 'April', 'May', 'June'])
    await chart.read('dots', 'desktop').should.have.length(6)
    await a11yAudit()
  })
})
