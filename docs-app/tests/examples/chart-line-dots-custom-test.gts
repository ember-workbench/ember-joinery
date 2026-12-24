import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartLineDotsCustom from 'docs-app/examples/chart-line-dots-custom'

module('Example | chart-line-dots-custom', function (hooks) {
  setupRenderingTest(hooks)

  test('each point drawn as an icon', async function () {
    await render(<template><ChartLineDotsCustom /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Line Chart - Custom Dots')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(ChartHarness)
    const dots = chart.dots('desktop')
    await the(dots).should.have.length(6)
    const [first] = dots
    const [point] = chart.seriesFor('desktop').points
    await chart.attributeOf(first!, 'width').should.equal('24')
    await chart.attributeOf(first!, 'stroke').should.equal('var(--color-desktop)')
    // centred on the point
    const x = Number(await chart.attributeOf(first!, 'x'))
    await the(Math.abs(x - (point!.x - 12)) < 0.01).should.be.true()
    await a11yAudit()
  })
})
