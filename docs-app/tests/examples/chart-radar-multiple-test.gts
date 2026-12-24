import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { PolarChartHarness } from '@ember-joinery/chart/test-support'
import ChartRadarMultiple from 'docs-app/examples/chart-radar-multiple'

module('Example | chart-radar-multiple', function (hooks) {
  setupRenderingTest(hooks)

  test('desktop and mobile', async function () {
    await render(<template><ChartRadarMultiple /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Radar Chart - Multiple')
    await card.read('description').should.equal('Showing total visitors for the last 6 months')
    const chart = card.find(PolarChartHarness)
    await the(chart.series.map(series => series.key)).should.eql(['desktop', 'mobile'])
    await chart.hover(0)
    await the(chart.tooltip?.label).should.equal('January')
    await the(chart.tooltip?.names).should.eql(['Desktop', 'Mobile'])
    await the(chart.tooltip?.entryValues).should.eql(['186', '80'])
    await a11yAudit()
  })
})
