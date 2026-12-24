import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { PolarChartHarness } from '@ember-joinery/chart/test-support'
import ChartRadialGrid from 'docs-app/examples/chart-radial-grid'

module('Example | chart-radial-grid', function (hooks) {
  setupRenderingTest(hooks)

  test('bars over round rings', async function () {
    await render(<template><ChartRadialGrid /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Radial Chart - Grid')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(PolarChartHarness)
    await the(chart.polarGrid?.type).should.equal('circle')
    // a ring at each band's middle
    await the(chart.polarGrid?.radii).should.have.length(5)
    await chart.read('backgroundSectors').should.have.length(0)
    await chart.hover(4)
    await the(chart.tooltip?.names).should.eql(['Other'])
    await a11yAudit()
  })
})
