import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartTooltipLabelCustom from 'docs-app/examples/chart-tooltip-label-custom'

module('Example | chart-tooltip-label-custom', function (hooks) {
  setupRenderingTest(hooks)

  test("the label from the config's activities", async function () {
    await render(<template><ChartTooltipLabelCustom /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Tooltip - Custom label')
    await card.read('description').should.equal('Tooltip with custom label from chartConfig.')
    const chart = card.find(ChartHarness)
    await the(chart.tooltip?.label).should.equal('Activities')
    await the(chart.tooltip?.indicator).should.equal('line')
    await a11yAudit()
  })
})
