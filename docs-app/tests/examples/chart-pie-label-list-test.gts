import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness } from '@ember-joinery/test-support'
import ChartPieLabelList from 'docs-app/examples/chart-pie-label-list'
import { LabelledPie } from 'docs-app/tests/helpers/harnesses/examples/chart-pie-label-list'

module('Example | chart-pie-label-list', function (hooks) {
  setupRenderingTest(hooks)

  test("each sector named inside it, by its browser's config label", async function () {
    await render(<template><ChartPieLabelList /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Pie Chart - Label List')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(LabelledPie)
    await chart
      .read('labels', 'visitors')
      .should.eql(['Chrome', 'Safari', 'Firefox', 'Edge', 'Other'])
    await chart.classesOf('firstLabel').should.include('fill-background')
    await chart.attributeOf('firstLabel', 'font-size').should.equal('12')
    // in the background colour
    await chart
      .styleOf('firstLabel', 'fill')
      .should.equal(await card.styleOf('element', 'background-color'))

    await chart.hover(3)
    await chart.tooltip!.read('names').should.eql(['Visitors'])
    await chart.tooltip!.read('entryValues').should.eql(['173'])
    await a11yAudit()
  })
})
