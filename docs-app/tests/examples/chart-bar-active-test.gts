import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartBarActive from 'docs-app/examples/chart-bar-active'

module('Example | chart-bar-active', function (hooks) {
  setupRenderingTest(hooks)

  test('the third bar drawn dashed by the shape', async function () {
    await render(<template><ChartBarActive /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Bar Chart - Active')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(ChartHarness)
    const bars = chart.bars('visitors')
    await chart.read('xTicks').should.eql(['Chrome', 'Safari', 'Firefox', 'Edge', 'Other'])
    await chart.attributeOf(bars[2]!, 'fill').should.equal('var(--color-firefox)')
    await chart.attributeOf(bars[2]!, 'stroke').should.equal('var(--color-firefox)')
    await chart.attributeOf(bars[2]!, 'stroke-dasharray').should.equal('4')
    await chart.attributeOf(bars[2]!, 'fill-opacity').should.equal('0.8')
    await chart.attributeOf(bars[0]!, 'stroke-dasharray').should.be.null()
    await chart.attributeOf(bars[0]!, 'stroke-width').should.equal('2')

    await chart.hover(2)
    await chart.tooltip!.read('entryValues').should.eql(['275'])
    await a11yAudit()
  })
})
