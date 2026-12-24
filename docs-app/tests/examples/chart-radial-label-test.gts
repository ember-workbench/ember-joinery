import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import ChartRadialLabel from 'docs-app/examples/chart-radial-label'
import { LabelledRadial } from 'docs-app/tests/helpers/harnesses/examples/chart-radial-label'

module('Example | chart-radial-label', function (hooks) {
  setupRenderingTest(hooks)

  test('each bar labelled along its start', async function () {
    await render(<template><ChartRadialLabel /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Radial Chart - Label')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(LabelledRadial)
    await chart
      .read('labels', 'visitors')
      .should.eql(['chrome', 'safari', 'firefox', 'edge', 'other'])
    await chart.classesOf('firstLabel').should.include('capitalize')
    await chart.attributeOf('firstLabel', 'font-size').should.equal('11')
    // along an arc
    await chart.locate('firstLabelPath').should.not.be.absent()
    await the(chart.ring.startAngle).should.equal(-90)
    await the(chart.ring.endAngle).should.equal(380)
    await a11yAudit()
  })
})
