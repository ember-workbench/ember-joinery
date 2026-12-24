import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartExampleLegend from 'docs-app/examples/chart-example-legend'

module('Example | chart-example-legend', function (hooks) {
  setupRenderingTest(hooks)

  test('a legend under the bars', async function () {
    await render(<template><ChartExampleLegend /></template>)
    const chart = new ChartHarness()
    await the(chart.series.map(series => [series.key, series.type, series.fill])).should.eql([
      ['desktop', 'bar', 'var(--color-desktop)'],
      ['mobile', 'bar', 'var(--color-mobile)'],
    ])
    await chart.read('bars', 'desktop').should.have.length(6)
    await chart.read('color', 'desktop').should.equal('#2563eb')
    await chart.legend!.read('labels').should.eql(['Desktop', 'Mobile'])
    await chart.hover(5)
    await chart.tooltip!.read('label').should.equal('June')
    await a11yAudit()
  })
})
