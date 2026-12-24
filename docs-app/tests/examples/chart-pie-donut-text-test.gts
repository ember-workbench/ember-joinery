import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import ChartPieDonutText from 'docs-app/examples/chart-pie-donut-text'
import { DonutChartHarness } from 'docs-app/tests/helpers/harnesses/examples/chart-pie-donut-text'

module('Example | chart-pie-donut-text', function (hooks) {
  setupRenderingTest(hooks)

  test("the total visitors in the donut's hole", async function () {
    await render(<template><ChartPieDonutText /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Pie Chart - Donut with Text')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(DonutChartHarness)
    await chart.textOf('centerTotal').should.equal('1,125')
    await chart.classesOf('centerTotal').should.include('text-3xl')
    await chart.textOf('centerCaption').should.equal('Visitors')
    // in the middle
    const x = Number(await chart.attributeOf('centerTotal', 'x'))
    await the(x).should.equal(chart.width / 2)
    // and below it
    const y = Number(await chart.attributeOf('centerCaption', 'y'))
    await the(y).should.equal(chart.height / 2 + 24)

    await chart.hover(2)
    await chart.tooltip!.read('entryValues').should.eql(['287'])
    await a11yAudit()
  })
})
