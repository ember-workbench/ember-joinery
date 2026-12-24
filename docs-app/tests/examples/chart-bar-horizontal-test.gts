import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartBarHorizontal from 'docs-app/examples/chart-bar-horizontal'

module('Example | chart-bar-horizontal', function (hooks) {
  setupRenderingTest(hooks)

  test('the months down the y-axis, each bar running right', async function () {
    await render(<template><ChartBarHorizontal /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Bar Chart - Horizontal')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(ChartHarness)
    await chart.read('yTicks').should.eql(['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'])
    // the x-axis is hidden
    await chart.read('xTicks').should.eql([])
    const [januaryBar, februaryBar] = chart.bars('desktop')
    const january = await chart.boxOf(januaryBar!)
    const february = await chart.boxOf(februaryBar!)
    // January above February
    await the(january.top < february.top).should.be.true()
    // February (305) longer than January (186)
    await the(february.width > january.width).should.be.true()

    await chart.hover(1)
    await chart.tooltip!.read('entryValues').should.eql(['305'])
    await a11yAudit()
  })
})
