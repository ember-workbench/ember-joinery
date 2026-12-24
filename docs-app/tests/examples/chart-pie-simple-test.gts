import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartPieSimple from 'docs-app/examples/chart-pie-simple'

module('Example | chart-pie-simple', function (hooks) {
  setupRenderingTest(hooks)

  test("a sector per browser, in its row's fill", async function () {
    await render(<template><ChartPieSimple /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Pie Chart')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(ChartHarness)
    await chart.read('isPie').should.be.true()
    await chart
      .read('sectorNames', 'visitors')
      .should.eql(['chrome', 'safari', 'firefox', 'edge', 'other'])
    await the(chart.sectors('visitors').map(sector => sector.getAttribute('fill'))).should.eql([
      'var(--color-chrome)',
      'var(--color-safari)',
      'var(--color-firefox)',
      'var(--color-edge)',
      'var(--color-other)',
    ])
    // aspect-square
    await chart.read('width').should.equal(chart.height)

    await chart.hover(0)
    // hideLabel
    await chart.tooltip!.read('label').should.be.null()
    await chart.tooltip!.read('names').should.eql(['Chrome'])
    await chart.tooltip!.read('entryValues').should.eql(['275'])
    await chart.hover(4)
    await chart.tooltip!.read('names').should.eql(['Other'])
    await a11yAudit()
  })
})
