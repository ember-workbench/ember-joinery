import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { PolarChartHarness } from '@ember-joinery/chart/test-support'
import ChartRadialText from 'docs-app/examples/chart-radial-text'

module('Example | chart-radial-text', function (hooks) {
  setupRenderingTest(hooks)

  test('a rounded bar, its value in the middle', async function () {
    await render(<template><ChartRadialText /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Radial Chart - Text')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(PolarChartHarness)
    await the(chart.polarGrid?.radii).should.eql([90, 80])
    const [bar] = chart.radialBars('visitors')
    // rounded corners
    await the(bar!.getAttribute('d')!.includes('A4,4')).should.be.true()
    await chart.textOf('radiusAxis').should.equal('200Visitors')
    await the(chart.ring.endAngle).should.equal(250)
    await a11yAudit()
  })
})
