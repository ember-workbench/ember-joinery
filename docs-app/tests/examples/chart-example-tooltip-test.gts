import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartExampleTooltip from 'docs-app/examples/chart-example-tooltip'

module('Example | chart-example-tooltip', function (hooks) {
  setupRenderingTest(hooks)

  test('a tooltip on hover', async function () {
    await render(<template><ChartExampleTooltip /></template>)
    const chart = new ChartHarness()
    await the(chart.series.map(series => [series.key, series.type, series.fill])).should.eql([
      ['desktop', 'bar', 'var(--color-desktop)'],
      ['mobile', 'bar', 'var(--color-mobile)'],
    ])
    await chart.read('bars', 'desktop').should.have.length(6)
    await chart.read('color', 'desktop').should.equal('#2563eb')
    await chart.hover(0)
    const tooltip = chart.tooltip!
    await tooltip.read('label').should.equal('January')
    await tooltip.read('names').should.eql(['Desktop', 'Mobile'])
    await tooltip.read('entryValues').should.eql(['186', '80'])
    // a band under the pointer
    await chart.classesOf('cursor').should.include('recharts-rectangle')
    await a11yAudit()
  })
})
