import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartTooltipDefault from 'docs-app/examples/chart-tooltip-default'

module('Example | chart-tooltip-default', function (hooks) {
  setupRenderingTest(hooks)

  test('shows the second day to begin with', async function () {
    await render(<template><ChartTooltipDefault /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Tooltip - Default')
    await card.read('description').should.equal('Default tooltip with ChartTooltipContent.')
    const chart = card.find(ChartHarness)
    await chart.read('xTicks').should.eql(['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'])
    // defaultIndex={1}
    await chart.read('isTooltipVisible').should.be.true()
    await the(chart.tooltip?.label).should.equal('2024-07-16')
    await the(chart.tooltip?.names).should.eql(['Running', 'Swimming'])
    await the(chart.tooltip?.entryValues).should.eql(['380', '420'])
    await the(chart.tooltip?.indicator).should.equal('dot')
    await chart.hover(3)
    await the(chart.tooltip?.label).should.equal('2024-07-18')
    await a11yAudit()
  })
})
