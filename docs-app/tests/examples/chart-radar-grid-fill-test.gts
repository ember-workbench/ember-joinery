import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { PolarChartHarness } from '@ember-joinery/chart/test-support'
import ChartRadarGridFill from 'docs-app/examples/chart-radar-grid-fill'

module('Example | chart-radar-grid-fill', function (hooks) {
  setupRenderingTest(hooks)

  test('filled polygon rings', async function () {
    await render(<template><ChartRadarGridFill /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Radar Chart - Grid Filled')
    await card.read('description').should.equal('Showing total visitors for the last 6 months')
    const chart = card.find(PolarChartHarness)
    const grid = chart.polarGrid!
    await the(grid.type).should.equal('polygon')
    await chart.classesOf(grid.rings[2]!).should.include('opacity-20')
    await chart.classesOf(grid.spokes[2]!).should.include('opacity-20')
    await a11yAudit()
  })
})
