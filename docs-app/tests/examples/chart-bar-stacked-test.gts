import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartBarStacked from 'docs-app/examples/chart-bar-stacked'

module('Example | chart-bar-stacked', function (hooks) {
  setupRenderingTest(hooks)

  test('mobile stacked on desktop, rounded at the ends, with a legend', async function () {
    await render(<template><ChartBarStacked /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Bar Chart - Stacked + Legend')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(ChartHarness)
    const [desktop] = chart.bars('desktop')
    const [mobile] = chart.bars('mobile')
    const desktopBox = await chart.boxOf(desktop!)
    const mobileBox = await chart.boxOf(mobile!)
    // mobile sits on top of desktop
    await the(Math.round(mobileBox.bottom)).should.equal(Math.round(desktopBox.top))
    // in one bar
    await the(Math.round(mobileBox.left)).should.equal(Math.round(desktopBox.left))
    await chart.legend!.read('labels').should.eql(['Desktop', 'Mobile'])

    await chart.hover(0)
    await chart.tooltip!.read('entryValues').should.eql(['186', '80'])
    // the band under the pointer
    await chart.read('cursor').should.not.be.null()
    await a11yAudit()
  })
})
