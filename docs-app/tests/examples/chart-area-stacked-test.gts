import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartAreaStacked from 'docs-app/examples/chart-area-stacked'

module('Example | chart-area-stacked', function (hooks) {
  setupRenderingTest(hooks)

  test('mobile and desktop stacked, with both in the tooltip', async function () {
    await render(<template><ChartAreaStacked /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Area Chart - Stacked')
    await card.read('description').should.equal('Showing total visitors for the last 6 months')
    const chart = card.find(ChartHarness)
    const mobile = chart.seriesFor('mobile')
    const desktop = chart.seriesFor('desktop')
    // desktop sits on mobile in each row
    await the(mobile.points.every((point, i) => desktop.points[i]!.y < point.y)).should.be.true()
    await chart.hover(1)
    await chart.tooltip!.read('names').should.eql(['Desktop', 'Mobile'])
    // each its own value, not the stack
    await chart.tooltip!.read('entryValues').should.eql(['305', '200'])
    await a11yAudit()
  })
})
