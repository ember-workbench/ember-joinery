import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartAreaStackedExpand from 'docs-app/examples/chart-area-stacked-expand'

module('Example | chart-area-stacked-expand', function (hooks) {
  setupRenderingTest(hooks)

  test('three areas stacked to 100%', async function () {
    await render(<template><ChartAreaStackedExpand /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Area Chart - Stacked Expanded')
    await card.read('description').should.equal('Showing total visitors for the last 6months')
    const chart = card.find(ChartHarness)
    await the(chart.series.map(series => series.key)).should.eql(['other', 'mobile', 'desktop'])
    // the top area reaches 100% in every month
    await the(
      chart.seriesFor('desktop').points.every(point => point.y === chart.plot.y),
    ).should.be.true()
    await chart.hover(0)
    await chart.tooltip!.read('names').should.eql(['Desktop', 'Mobile', 'Other'])
    await chart.tooltip!.read('entryValues').should.eql(['186', '80', '45'])
    await a11yAudit()
  })
})
