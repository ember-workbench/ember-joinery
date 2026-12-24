import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartAreaDefault from 'docs-app/examples/chart-area-default'

module('Example | chart-area-default', function (hooks) {
  setupRenderingTest(hooks)

  test('a natural area over six months, with a line tooltip', async function () {
    await render(<template><ChartAreaDefault /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Area Chart')
    await card.read('description').should.equal('Showing total visitors for the last 6 months')
    const chart = card.find(ChartHarness)
    const area = chart.seriesFor('desktop')
    await the(area.type).should.equal('area')
    await the(area.fill).should.equal('var(--color-desktop)')
    // a natural curve
    await the(area.path!.includes('C')).should.be.true()
    await chart.read('xTicks').should.eql(['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'])
    // no vertical grid lines
    await the(chart.gridLines.vertical).should.eql([])

    await chart.hover(1)
    const tooltip = chart.tooltip!
    await tooltip.read('indicator').should.equal('line')
    await tooltip.read('label').should.equal('February')
    await tooltip.read('names').should.eql(['Desktop'])
    await tooltip.read('entryValues').should.eql(['305'])
    // no cursor
    await chart.read('cursor').should.be.null()
    // a dot at the point
    await chart.read('activeDots').should.have.length(1)
    await a11yAudit()
  })
})
