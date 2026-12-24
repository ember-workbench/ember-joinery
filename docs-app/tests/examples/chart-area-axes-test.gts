import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartAreaAxes from 'docs-app/examples/chart-area-axes'

module('Example | chart-area-axes', function (hooks) {
  setupRenderingTest(hooks)

  test('a y-axis with three ticks beside stacked areas', async function () {
    await render(<template><ChartAreaAxes /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Area Chart - Axes')
    await card.read('description').should.equal('Showing total visitors for the last 6 months')
    const chart = card.find(ChartHarness)
    await chart.read('xTicks').should.eql(['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'])
    // tickCount={3}: nice ticks over the stacked total
    await the(chart.yTicks.every(tick => ['0', '300', '600'].includes(tick))).should.be.true()
    await the(chart.yTicks.at(-1)).should.equal('600')
    // the y-axis is 60px wide, less the -20 margin
    await the(chart.plot.x).should.equal(40)
    await a11yAudit()
  })
})
