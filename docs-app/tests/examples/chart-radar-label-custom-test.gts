import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness } from '@ember-joinery/test-support'
import ChartRadarLabelCustom from 'docs-app/examples/chart-radar-label-custom'
import { LabelledRadar } from 'docs-app/tests/helpers/harnesses/examples/chart-radar-label-custom'

module('Example | chart-radar-label-custom', function (hooks) {
  setupRenderingTest(hooks)

  test("each month's values over its name", async function () {
    await render(<template><ChartRadarLabelCustom /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Radar Chart - Custom Label')
    await card.read('description').should.equal('Showing total visitors for the last 6 months')
    const chart = card.find(LabelledRadar)
    await chart
      .read('angleTicks')
      .should.eql([
        '186/80January',
        '305/200February',
        '237/120March',
        '73/190April',
        '209/130May',
        '214/140June',
      ])
    // January's label
    await chart.attributeOf('firstAngleLabel', 'font-size').should.equal('13')
    await chart.attributeOf('firstAngleLabel', 'font-weight').should.equal('500')
    await chart.read('series').should.have.length(2)
    await a11yAudit()
  })
})
