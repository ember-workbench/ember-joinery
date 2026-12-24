import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { PolarChartHarness } from '@ember-joinery/chart/test-support'
import ChartRadarGridCustom from 'docs-app/examples/chart-radar-grid-custom'

module('Example | chart-radar-grid-custom', function (hooks) {
  setupRenderingTest(hooks)

  test('one ring at a given radius', async function () {
    await render(<template><ChartRadarGridCustom /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Radar Chart - Grid Custom')
    await card.read('description').should.equal('Showing total visitors for the last 6 months')
    const chart = card.find(PolarChartHarness)
    await the(chart.polarGrid?.radii).should.eql([90])
    await the(chart.polarGrid?.spokes).should.eql([])
    await chart.attributeOf(chart.polarGrid!.rings[0]!, 'stroke-width').should.equal('1')
    await a11yAudit()
  })
})
