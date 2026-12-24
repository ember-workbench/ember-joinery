import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { PolarChartHarness } from '@ember-joinery/chart/test-support'
import ChartRadialSimple from 'docs-app/examples/chart-radial-simple'

module('Example | chart-radial-simple', function (hooks) {
  setupRenderingTest(hooks)

  test('a bar round the chart for each browser', async function () {
    await render(<template><ChartRadialSimple /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Radial Chart')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(PolarChartHarness)
    await chart.read('layout').should.equal('radial')
    const bars = chart.radialBars('visitors')
    await chart.read('radialBars', 'visitors').should.have.length(5)
    await chart.attributeOf(bars[0]!, 'fill').should.equal('var(--color-chrome)')
    // a track behind each
    await chart.read('backgroundSectors').should.have.length(5)
    await chart.hover(1)
    // hideLabel
    await the(chart.tooltip?.label).should.be.null()
    // named by browser
    await the(chart.tooltip?.names).should.eql(['Safari'])
    await the(chart.tooltip?.entryValues).should.eql(['200'])
    await a11yAudit()
  })
})
