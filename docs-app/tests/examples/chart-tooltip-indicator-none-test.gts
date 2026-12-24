import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartTooltipIndicatorNone from 'docs-app/examples/chart-tooltip-indicator-none'

module('Example | chart-tooltip-indicator-none', function (hooks) {
  setupRenderingTest(hooks)

  test('no indicators', async function () {
    await render(<template><ChartTooltipIndicatorNone /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Tooltip - No Indicator')
    await card.read('description').should.equal('Tooltip with no indicator.')
    const chart = card.find(ChartHarness)
    await the(chart.tooltip?.items.map(item => item.indicator)).should.eql([null, null])
    await the(chart.tooltip?.label).should.equal('2024-07-16')
    await a11yAudit()
  })
})
