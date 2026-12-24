import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartLineLabelCustom from 'docs-app/examples/chart-line-label-custom'

module('Example | chart-line-label-custom', function (hooks) {
  setupRenderingTest(hooks)

  test("each point labelled with its browser's config label", async function () {
    await render(<template><ChartLineLabelCustom /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Line Chart - Custom Label')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(ChartHarness)
    await chart
      .read('labels', 'visitors')
      .should.eql(['Chrome', 'Safari', 'Firefox', 'Edge', 'Other'])
    // no x-axis
    await chart.read('xTicks').should.eql([])
    await chart.hover(0)
    // nameKey="visitors"
    await chart.tooltip!.read('names').should.eql(['Visitors'])
    await a11yAudit()
  })
})
