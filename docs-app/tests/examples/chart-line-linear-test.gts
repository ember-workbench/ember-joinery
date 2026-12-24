import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartLineLinear from 'docs-app/examples/chart-line-linear'

module('Example | chart-line-linear', function (hooks) {
  setupRenderingTest(hooks)

  test('straight lines between the points', async function () {
    await render(<template><ChartLineLinear /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Line Chart - Linear')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(ChartHarness)
    const line = chart.seriesFor('desktop')
    // no curves
    await the(line.path!.includes('C')).should.be.false()
    await the(line.points).should.have.length(6)
    await chart.hover(0)
    await chart.tooltip!.read('entryValues').should.eql(['186'])
    await a11yAudit()
  })
})
