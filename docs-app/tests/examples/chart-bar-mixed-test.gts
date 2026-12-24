import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartBarMixed from 'docs-app/examples/chart-bar-mixed'

module('Example | chart-bar-mixed', function (hooks) {
  setupRenderingTest(hooks)

  test("each browser's bar in its own colour, named by the config", async function () {
    await render(<template><ChartBarMixed /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Bar Chart - Mixed')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(ChartHarness)
    await chart.read('yTicks').should.eql(['Chrome', 'Safari', 'Firefox', 'Edge', 'Other'])
    // each row's fill
    await the(chart.bars('visitors').map(bar => bar.getAttribute('fill'))).should.eql([
      'var(--color-chrome)',
      'var(--color-safari)',
      'var(--color-firefox)',
      'var(--color-edge)',
      'var(--color-other)',
    ])

    await chart.hover(1)
    await chart.tooltip!.read('names').should.eql(['Visitors'])
    await chart.tooltip!.read('entryValues').should.eql(['200'])
    await the(
      chart.tooltip!.items[0]!.indicator!.getAttribute('style')!.includes('var(--color-safari)'),
    ).should.be.true()
    await a11yAudit()
  })
})
