import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartExampleGrid from 'docs-app/examples/chart-example-grid'

module('Example | chart-example-grid', function (hooks) {
  setupRenderingTest(hooks)

  test('a grid behind the bars', async function () {
    await render(<template><ChartExampleGrid /></template>)
    const chart = new ChartHarness()
    await the(chart.series.map(series => [series.key, series.type, series.fill])).should.eql([
      ['desktop', 'bar', 'var(--color-desktop)'],
      ['mobile', 'bar', 'var(--color-mobile)'],
    ])
    await chart.read('bars', 'desktop').should.have.length(6)
    await chart.read('color', 'desktop').should.equal('#2563eb')
    // horizontal lines
    await the(chart.gridLines.horizontal.length > 1).should.be.true()
    // vertical={false}
    await the(chart.gridLines.vertical).should.eql([])
    await a11yAudit()
  })
})
