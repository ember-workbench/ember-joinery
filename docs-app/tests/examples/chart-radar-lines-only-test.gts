import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { PolarChartHarness } from '@ember-joinery/chart/test-support'
import ChartRadarLinesOnly from 'docs-app/examples/chart-radar-lines-only'

module('Example | chart-radar-lines-only', function (hooks) {
  setupRenderingTest(hooks)

  test('outlines with no fill', async function () {
    await render(<template><ChartRadarLinesOnly /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Radar Chart - Lines Only')
    await card.read('description').should.equal('Showing total visitors for the last 6 months')
    const chart = card.find(PolarChartHarness)
    const desktop = chart.polygon('desktop')
    await chart.attributeOf(desktop, 'fill-opacity').should.equal('0')
    await chart.attributeOf(desktop, 'stroke').should.equal('var(--color-desktop)')
    await chart.attributeOf(desktop, 'stroke-width').should.equal('2')
    await chart.attributeOf(chart.polygon('mobile'), 'stroke').should.equal('var(--color-mobile)')
    await the(chart.polarGrid?.spokes).should.eql([])
    await chart.hover(5)
    await the(chart.tooltip?.entryValues).should.eql(['174', '204'])
    await a11yAudit()
  })
})
