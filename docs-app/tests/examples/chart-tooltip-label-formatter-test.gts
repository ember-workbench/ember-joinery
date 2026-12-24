import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartTooltipLabelFormatter from 'docs-app/examples/chart-tooltip-label-formatter'

module('Example | chart-tooltip-label-formatter', function (hooks) {
  setupRenderingTest(hooks)

  test('the date written out', async function () {
    await render(<template><ChartTooltipLabelFormatter /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Tooltip - Label Formatter')
    await card.read('description').should.equal('Tooltip with label formatter.')
    const chart = card.find(ChartHarness)
    await the(chart.tooltip?.label).should.equal('July 16, 2024')
    await chart.hover(4)
    await the(chart.tooltip?.label).should.equal('July 19, 2024')
    await a11yAudit()
  })
})
