import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartAreaLinear from 'docs-app/examples/chart-area-linear'

module('Example | chart-area-linear', function (hooks) {
  setupRenderingTest(hooks)

  test('straight lines between the points, and a tooltip without a label', async function () {
    await render(<template><ChartAreaLinear /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Area Chart - Linear')
    await card.read('description').should.equal('Showing total visitors for the last 6 months')
    const chart = card.find(ChartHarness)
    const area = chart.seriesFor('desktop')
    // type="linear": no curves
    await the(area.path!.includes('C')).should.be.false()
    await chart.hover(3)
    // hideLabel
    await chart.tooltip!.read('label').should.be.null()
    await chart.tooltip!.read('indicator').should.equal('dot')
    await chart.tooltip!.read('entryValues').should.eql(['73'])
    await a11yAudit()
  })
})
