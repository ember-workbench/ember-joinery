import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartTooltipIndicatorLine from 'docs-app/examples/chart-tooltip-indicator-line'

module('Example | chart-tooltip-indicator-line', function (hooks) {
  setupRenderingTest(hooks)

  test('a line indicator', async function () {
    await render(<template><ChartTooltipIndicatorLine /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Tooltip - Line Indicator')
    await card.read('description').should.equal('Tooltip with line indicator.')
    const chart = card.find(ChartHarness)
    await the(chart.tooltip?.indicator).should.equal('line')
    await the(chart.tooltip?.entryValues).should.eql(['380', '420'])
    await a11yAudit()
  })
})
