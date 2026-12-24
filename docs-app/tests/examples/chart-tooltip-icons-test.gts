import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartTooltipIcons from 'docs-app/examples/chart-tooltip-icons'
import { IconTooltip } from 'docs-app/tests/helpers/harnesses/examples/chart-tooltip-icons'

module('Example | chart-tooltip-icons', function (hooks) {
  setupRenderingTest(hooks)

  test("each entry's icon, in place of its indicator", async function () {
    await render(<template><ChartTooltipIcons /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Tooltip - Icons')
    await card.read('description').should.equal('Tooltip with icons.')
    const chart = card.find(ChartHarness)
    const items = chart.tooltip!.items
    await the(items.map(item => item.indicator)).should.eql([null, null])
    // the two icons
    await chart.find(IconTooltip).read('icons').should.have.length(2)
    await the(chart.tooltip?.label).should.be.null()
    await a11yAudit()
  })
})
