import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartPieSeparatorNone from 'docs-app/examples/chart-pie-separator-none'

module('Example | chart-pie-separator-none', function (hooks) {
  setupRenderingTest(hooks)

  test('the sectors with no line between them', async function () {
    await render(<template><ChartPieSeparatorNone /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Pie Chart - Separator None')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(ChartHarness)
    const sectors = chart.sectors('visitors')
    await the(sectors).should.have.length(5)
    for (const sector of sectors) await chart.attributeOf(sector, 'stroke').should.equal('0')

    await chart.hover(1)
    await chart.tooltip!.read('names').should.eql(['Safari'])
    await a11yAudit()
  })
})
