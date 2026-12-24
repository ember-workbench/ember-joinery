import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartTooltipLabelNone from 'docs-app/examples/chart-tooltip-label-none'

module('Example | chart-tooltip-label-none', function (hooks) {
  setupRenderingTest(hooks)

  test('no label and no indicators', async function () {
    await render(<template><ChartTooltipLabelNone /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Tooltip - No Label')
    await card.read('description').should.equal('Tooltip with no label.')
    const chart = card.find(ChartHarness)
    await the(chart.tooltip?.label).should.be.null()
    await the(chart.tooltip?.items.map(item => item.indicator)).should.eql([null, null])
    await the(chart.tooltip?.names).should.eql(['Running', 'Swimming'])
    await a11yAudit()
  })
})
