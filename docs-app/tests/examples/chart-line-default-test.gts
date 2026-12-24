import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartLineDefault from 'docs-app/examples/chart-line-default'

module('Example | chart-line-default', function (hooks) {
  setupRenderingTest(hooks)

  test('a natural line without dots', async function () {
    await render(<template><ChartLineDefault /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Line Chart')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(ChartHarness)
    const line = chart.seriesFor('desktop')
    await the(line.type).should.equal('line')
    await the(line.stroke).should.equal('var(--color-desktop)')
    // a natural curve
    await the(line.path!.includes('C')).should.be.true()
    // dot={false}
    await chart.read('dots', 'desktop').should.eql([])
    await chart.read('xTicks').should.eql(['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'])
    await chart.hover(4)
    // hideLabel
    await chart.tooltip!.read('label').should.be.null()
    await chart.tooltip!.read('entryValues').should.eql(['209'])
    await a11yAudit()
  })
})
