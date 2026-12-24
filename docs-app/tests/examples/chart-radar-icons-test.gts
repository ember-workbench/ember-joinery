import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { PolarChartHarness } from '@ember-joinery/chart/test-support'
import ChartRadarIcons from 'docs-app/examples/chart-radar-icons'

module('Example | chart-radar-icons', function (hooks) {
  setupRenderingTest(hooks)

  test("the legend shows each series' icon", async function () {
    await render(<template><ChartRadarIcons /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Radar Chart - Icons')
    await card.read('description').should.equal('Showing total visitors for the last 6 months')
    const chart = card.find(PolarChartHarness)
    await the(chart.legend?.labels).should.eql(['Desktop', 'Mobile'])
    // icons, not swatches
    await the(chart.legend?.items.map(item => item.swatch)).should.eql([null, null])
    await chart.legend!.classesOf().should.include('mt-8')
    await chart.hover(3)
    await the(chart.tooltip?.indicator).should.equal('line')
    await the(chart.tooltip?.entryValues).should.eql(['73', '190'])
    await a11yAudit()
  })
})
