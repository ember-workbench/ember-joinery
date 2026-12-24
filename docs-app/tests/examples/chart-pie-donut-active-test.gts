import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartPieDonutActive from 'docs-app/examples/chart-pie-donut-active'

module('Example | chart-pie-donut-active', function (hooks) {
  setupRenderingTest(hooks)

  test('the first sector drawn 10px further out by the shape', async function () {
    await render(<template><ChartPieDonutActive /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Pie Chart - Donut Active')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(ChartHarness)
    const [chrome, safari] = await Promise.all(
      chart.sectors('visitors').map(async sector => (await chart.attributeOf(sector, 'd'))!),
    )
    const radius = (d: string) => Number(/A (\d+(?:\.\d+)?),/.exec(d.replace(/\s+/g, ' '))![1])
    await the(radius(chrome!) - radius(safari!)).should.equal(10)
    await chart.attributeOf(chart.sectors('visitors')[0]!, 'stroke-width').should.equal('5')

    await chart.hover(0)
    await chart.tooltip!.read('names').should.eql(['Chrome'])
    await a11yAudit()
  })
})
