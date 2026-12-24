import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartLineStep from 'docs-app/examples/chart-line-step'

module('Example | chart-line-step', function (hooks) {
  setupRenderingTest(hooks)

  test('steps between the points', async function () {
    await render(<template><ChartLineStep /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Line Chart - Step')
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
