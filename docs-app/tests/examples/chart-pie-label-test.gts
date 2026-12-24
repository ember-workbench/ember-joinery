import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness } from '@ember-joinery/test-support'
import ChartPieLabel from 'docs-app/examples/chart-pie-label'
import { LabelledPie } from 'docs-app/tests/helpers/harnesses/examples/chart-pie-label'

module('Example | chart-pie-label', function (hooks) {
  setupRenderingTest(hooks)

  test("each sector's value outside it, with a line to it", async function () {
    await render(<template><ChartPieLabel /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Pie Chart - Label')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(LabelledPie)
    await chart.read('labels', 'visitors').should.eql(['275', '200', '187', '173', '90'])
    const lines = chart.labelLines('visitors')
    await chart.read('labelLines', 'visitors').should.have.length(5)
    await chart.attributeOf(lines[0]!, 'stroke').should.equal('var(--color-chrome)')
    const [label] = chart.labelTexts
    // the container's class turns the labels the foreground colour
    await chart.styleOf(label!, 'fill').should.equal(await card.styleOf('element', 'color'))

    await chart.hover(2)
    await chart.tooltip!.read('names').should.eql(['Firefox'])
    await a11yAudit()
  })
})
