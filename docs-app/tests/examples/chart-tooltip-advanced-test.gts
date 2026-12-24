import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartTooltipAdvanced from 'docs-app/examples/chart-tooltip-advanced'

module('Example | chart-tooltip-advanced', function (hooks) {
  setupRenderingTest(hooks)

  test('each entry in kcal, and the total', async function () {
    await render(<template><ChartTooltipAdvanced /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Tooltip - Advanced')
    await card.read('description').should.equal('Tooltip with custom formatter and total.')
    const chart = card.find(ChartHarness)
    await the(chart.tooltip?.text).should.equal('Running 380 kcal Swimming 420 kcal Total 800 kcal')
    await chart.tooltip!.classesOf().should.include('w-[180px]')
    await chart.hover(4)
    await the(chart.tooltip?.text).should.equal('Running 600 kcal Swimming 350 kcal Total 950 kcal')
    await a11yAudit()
  })
})
