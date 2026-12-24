import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { PolarChartHarness } from '@ember-joinery/chart/test-support'
import ChartRadarDots from 'docs-app/examples/chart-radar-dots'

module('Example | chart-radar-dots', function (hooks) {
  setupRenderingTest(hooks)

  test('a dot at each point', async function () {
    await render(<template><ChartRadarDots /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Radar Chart - Dots')
    await card.read('description').should.equal('Showing total visitors for the last 6 months')
    const chart = card.find(PolarChartHarness)
    const dots = chart.dots('desktop')
    await the(dots).should.have.length(6)
    await chart.attributeOf(dots[0]!, 'r').should.equal('4')
    await chart.attributeOf(dots[0]!, 'fill-opacity').should.equal('1')
    await chart.attributeOf(dots[0]!, 'fill').should.equal('var(--color-desktop)')
    const [point] = chart.seriesFor('desktop').points
    const cy = Number(await chart.attributeOf(dots[0]!, 'cy'))
    // on the point
    await the(Math.abs(cy - point!.y) < 0.01).should.be.true()
    await a11yAudit()
  })
})
