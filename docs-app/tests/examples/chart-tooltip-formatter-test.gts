import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartTooltipFormatter from 'docs-app/examples/chart-tooltip-formatter'

module('Example | chart-tooltip-formatter', function (hooks) {
  setupRenderingTest(hooks)

  test('each entry in kcal', async function () {
    await render(<template><ChartTooltipFormatter /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Tooltip - Formatter')
    await card.read('description').should.equal('Tooltip with custom formatter .')
    const chart = card.find(ChartHarness)
    await the(chart.tooltip?.text).should.equal('Running 380 kcal Swimming 420 kcal')
    await a11yAudit()
  })
})
