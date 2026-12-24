import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import ChartAreaLegend from 'docs-app/examples/chart-area-legend'
import { LegendChart } from 'docs-app/tests/helpers/harnesses/examples/chart-area-legend'

module('Example | chart-area-legend', function (hooks) {
  setupRenderingTest(hooks)

  test('stacked areas with a legend', async function () {
    await render(<template><ChartAreaLegend /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Area Chart - Legend')
    await card.read('description').should.equal('Showing total visitors for the last 6 months')
    const chart = card.find(LegendChart)
    await chart.legend!.read('labels').should.eql(['Desktop', 'Mobile'])
    await chart.read('desktopSwatchColor').should.equal('var(--color-desktop)')
    const legend = await chart.boxOf('legendWrapper')
    // the legend takes room below the plot
    await the(
      chart.plot.y + chart.plot.height <= chart.height - Math.round(legend.height),
    ).should.be.true()
    await a11yAudit()
  })
})
