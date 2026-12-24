import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartLineDots from 'docs-app/examples/chart-line-dots'

module('Example | chart-line-dots', function (hooks) {
  setupRenderingTest(hooks)

  test('a dot at every point, and a bigger one at the active point', async function () {
    await render(<template><ChartLineDots /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Line Chart - Dots')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(ChartHarness)
    const dots = chart.dots('desktop')
    await chart.read('dots', 'desktop').should.have.length(6)
    await chart.attributeOf(dots[0]!, 'fill').should.equal('var(--color-desktop)')
    await chart.attributeOf(dots[0]!, 'r').should.equal('3')
    await chart.hover(1)
    const [active] = chart.activeDots
    // activeDot={{r: 6}}
    await chart.attributeOf(active!, 'r').should.equal('6')
    await a11yAudit()
  })
})
