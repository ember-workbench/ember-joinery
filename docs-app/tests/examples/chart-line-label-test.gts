import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import ChartLineLabel from 'docs-app/examples/chart-line-label'
import { LabelledChart } from 'docs-app/tests/helpers/harnesses/examples/chart-line-label'

module('Example | chart-line-label', function (hooks) {
  setupRenderingTest(hooks)

  test('each point labelled with its value', async function () {
    await render(<template><ChartLineLabel /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Line Chart - Label')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(LabelledChart)
    await chart.read('labels', 'desktop').should.eql(['186', '305', '237', '73', '209', '214'])
    await chart.classesOf('firstLabel').should.include('fill-foreground')
    await chart.attributeOf('firstLabel', 'font-size').should.equal('12')
    const y = Number(await chart.attributeOf('firstLabel', 'y'))
    const [point] = chart.seriesFor('desktop').points
    // offset={12} above the point
    await the(Math.abs(y - (point!.y - 12)) < 0.01).should.be.true()
    await a11yAudit()
  })
})
