import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { PolarChartHarness } from '@ember-joinery/chart/test-support'
import ChartRadarDefault from 'docs-app/examples/chart-radar-default'

module('Example | chart-radar-default', function (hooks) {
  setupRenderingTest(hooks)

  test('a radar of desktop visitors, round the months', async function () {
    await render(<template><ChartRadarDefault /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Radar Chart')
    await card.read('description').should.equal('Showing total visitors for the last 6 months')
    const chart = card.find(PolarChartHarness)
    await chart.read('layout').should.equal('centric')
    await chart
      .read('angleTicks')
      .should.eql(['January', 'February', 'March', 'April', 'May', 'June'])
    await the(chart.polarGrid?.type).should.equal('polygon')
    // a ring at each of the radius axis ticks
    await the(chart.polarGrid?.radii).should.have.length(5)
    const polygon = chart.polygon('desktop')
    await chart.attributeOf(polygon, 'fill').should.equal('var(--color-desktop)')
    await chart.attributeOf(polygon, 'fill-opacity').should.equal('0.6')
    // no dots
    await chart.read('dots', 'desktop').should.eql([])
    await chart.hover(1)
    await the(chart.tooltip?.label).should.equal('February')
    await the(chart.tooltip?.names).should.eql(['Desktop'])
    await the(chart.tooltip?.entryValues).should.eql(['305'])
    // cursor={false}
    await chart.read('cursor').should.be.null()
    await a11yAudit()
  })
})
