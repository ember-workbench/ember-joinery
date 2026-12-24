import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartPieDonut from 'docs-app/examples/chart-pie-donut'

module('Example | chart-pie-donut', function (hooks) {
  setupRenderingTest(hooks)

  test('a donut: each sector a ring', async function () {
    await render(<template><ChartPieDonut /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Pie Chart - Donut')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(ChartHarness)
    const [chrome] = chart.sectors('visitors')
    const d = chrome!.getAttribute('d')!.replace(/\s+/g, ' ')
    // an inner radius of 60
    await the(d.includes('A 60,60')).should.be.true()

    await chart.hover(0)
    await chart.tooltip!.read('names').should.eql(['Chrome'])
    await a11yAudit()
  })
})
