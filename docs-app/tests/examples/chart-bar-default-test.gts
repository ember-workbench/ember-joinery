import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartBarDefault from 'docs-app/examples/chart-bar-default'

module('Example | chart-bar-default', function (hooks) {
  setupRenderingTest(hooks)

  test('a bar per month, rounded, with a label-less tooltip', async function () {
    await render(<template><ChartBarDefault /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Bar Chart')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(ChartHarness)
    const bars = chart.bars('desktop')
    await chart.read('bars', 'desktop').should.have.length(6)
    await chart.attributeOf(bars[0]!, 'fill').should.equal('var(--color-desktop)')
    // radius 8
    await chart.attributeOf(bars[0]!, 'd').should.include('A 8,8')
    await chart.read('xTicks').should.eql(['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'])
    // no vertical grid lines
    await the(chart.gridLines.vertical).should.eql([])

    await chart.hover(1)
    // hideLabel
    await chart.tooltip!.read('label').should.be.null()
    await chart.tooltip!.read('names').should.eql(['Desktop'])
    await chart.tooltip!.read('entryValues').should.eql(['305'])
    // no cursor
    await chart.read('cursor').should.be.null()
    await a11yAudit()
  })
})
