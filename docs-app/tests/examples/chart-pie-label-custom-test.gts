import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness } from '@ember-joinery/test-support'
import ChartPieLabelCustom from 'docs-app/examples/chart-pie-label-custom'
import { PieChart } from 'docs-app/tests/helpers/harnesses/examples/chart-pie-label-custom'

module('Example | chart-pie-label-custom', function (hooks) {
  setupRenderingTest(hooks)

  test('each label drawn by a component, without a line', async function () {
    await render(<template><ChartPieLabelCustom /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Pie Chart - Custom Label')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(PieChart)
    await chart.read('labels', 'visitors').should.eql(['275', '200', '187', '173', '90'])
    // @labelLine={{false}}
    await chart.read('labelLines', 'visitors').should.have.length(0)
    await chart.attributeOf('firstLabel', 'fill').should.equal('var(--foreground)')
    await chart.attributeOf('firstLabel', 'text-anchor').should.equal('start')

    await chart.hover(0)
    // nameKey="visitors"
    await chart.tooltip!.read('names').should.eql(['Visitors'])
    await chart.tooltip!.read('entryValues').should.eql(['275'])
    await a11yAudit()
  })
})
