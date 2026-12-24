import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartBarMultiple from 'docs-app/examples/chart-bar-multiple'

module('Example | chart-bar-multiple', function (hooks) {
  setupRenderingTest(hooks)

  test('desktop and mobile side by side, with a dashed indicator', async function () {
    await render(<template><ChartBarMultiple /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Bar Chart - Multiple')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(ChartHarness)
    await the(chart.series.map(series => series.key)).should.eql(['desktop', 'mobile'])
    const [desktop] = chart.bars('desktop')
    const [mobile] = chart.bars('mobile')
    // January's mobile bar beside its desktop bar
    const desktopBox = await chart.boxOf(desktop!)
    const mobileBox = await chart.boxOf(mobile!)
    await the(desktopBox.right <= mobileBox.left).should.be.true()

    await chart.hover(3)
    await chart.tooltip!.read('indicator').should.equal('dashed')
    await chart.tooltip!.read('label').should.equal('April')
    await chart.tooltip!.read('names').should.eql(['Desktop', 'Mobile'])
    await chart.tooltip!.read('entryValues').should.eql(['73', '190'])
    await a11yAudit()
  })
})
