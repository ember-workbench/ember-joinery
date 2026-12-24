import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import ChartBarLabel from 'docs-app/examples/chart-bar-label'
import { BarChart } from 'docs-app/tests/helpers/harnesses/examples/chart-bar-label'

module('Example | chart-bar-label', function (hooks) {
  setupRenderingTest(hooks)

  test("each bar's value above it", async function () {
    await render(<template><ChartBarLabel /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Bar Chart - Label')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(BarChart)
    await chart.read('labels', 'desktop').should.eql(['186', '305', '237', '73', '209', '214'])
    await chart.classesOf('firstLabel').should.include('fill-foreground')
    await chart.attributeOf('firstLabel', 'font-size').should.equal('12')
    const [bar] = chart.bars('desktop')
    const label = await chart.boxOf('firstLabel')
    const barBox = await chart.boxOf(bar!)
    // above the bar
    await the(label.bottom <= barBox.top).should.be.true()
    // margin.top makes room for the labels
    await the(chart.plot.y).should.equal(20)
    await a11yAudit()
  })
})
