import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { PolarChartHarness } from '@ember-joinery/chart/test-support'
import ChartRadialShape from 'docs-app/examples/chart-radial-shape'

module('Example | chart-radial-shape', function (hooks) {
  setupRenderingTest(hooks)

  test('a bar over two rings, its value in the middle', async function () {
    await render(<template><ChartRadialShape /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Radial Chart - Shape')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(PolarChartHarness)
    const grid = chart.polarGrid!
    await the(grid.radii).should.eql([86, 74])
    await chart.classesOf(grid.rings[0]!).should.include('first:fill-muted')
    await chart.attributeOf(grid.rings[0]!, 'stroke').should.equal('none')
    await chart.read('radialBars', 'visitors').should.have.length(1)
    await chart.textOf('radiusAxis').should.equal('1,260Visitors')
    await a11yAudit()
  })
})
