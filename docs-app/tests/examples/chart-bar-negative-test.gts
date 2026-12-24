import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartBarNegative from 'docs-app/examples/chart-bar-negative'

module('Example | chart-bar-negative', function (hooks) {
  setupRenderingTest(hooks)

  test('negative months below the line, each Cell coloured by its sign', async function () {
    await render(<template><ChartBarNegative /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Bar Chart - Negative')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(ChartHarness)
    const bars = chart.bars('visitors')
    const fills = await Promise.all(bars.map(bar => chart.attributeOf(bar, 'fill')))
    await the(fills).should.eql([
      'var(--chart-1)',
      'var(--chart-1)',
      'var(--chart-2)',
      'var(--chart-1)',
      'var(--chart-2)',
      'var(--chart-1)',
    ])
    await chart
      .read('labels', 'visitors')
      .should.eql(['January', 'February', 'March', 'April', 'May', 'June'])
    const march = await chart.boxOf(bars[2]!)
    const april = await chart.boxOf(bars[3]!)
    // March's bar hangs below the zero line
    await the(march.top >= april.bottom - 1).should.be.true()

    await chart.hover(4)
    await chart.tooltip!.read('entryValues').should.eql(['-209'])
    // hideIndicator
    await the(chart.tooltip!.items[0]!.indicator).should.be.null()
    await a11yAudit()
  })
})
