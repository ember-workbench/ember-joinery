import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { PolarChartHarness } from '@ember-joinery/chart/test-support'
import ChartRadarGridCircleFill from 'docs-app/examples/chart-radar-grid-circle-fill'

module('Example | chart-radar-grid-circle-fill', function (hooks) {
  setupRenderingTest(hooks)

  test('filled round rings', async function () {
    await render(<template><ChartRadarGridCircleFill /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Radar Chart - Grid Circle Filled')
    await card.read('description').should.equal('Showing total visitors for the last 6 months')
    const chart = card.find(PolarChartHarness)
    const grid = chart.polarGrid!
    await the(grid.type).should.equal('circle')
    await chart.classesOf(grid.rings[4]!).should.include('opacity-20')
    await chart.classesOf(grid.rings[4]!).should.include('fill-(--color-desktop)')
    await chart.attributeOf(chart.polygon('desktop'), 'fill-opacity').should.equal('0.5')
    await a11yAudit()
  })
})
