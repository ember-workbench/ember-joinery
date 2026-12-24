import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartLineMultiple from 'docs-app/examples/chart-line-multiple'

module('Example | chart-line-multiple', function (hooks) {
  setupRenderingTest(hooks)

  test('two lines, both in the tooltip', async function () {
    await render(<template><ChartLineMultiple /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Line Chart - Multiple')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(ChartHarness)
    await the(chart.series.map(series => [series.key, series.stroke])).should.eql([
      ['desktop', 'var(--color-desktop)'],
      ['mobile', 'var(--color-mobile)'],
    ])
    await chart.hover(3)
    await chart.tooltip!.read('label').should.equal('April')
    await chart.tooltip!.read('names').should.eql(['Desktop', 'Mobile'])
    await chart.tooltip!.read('entryValues').should.eql(['73', '190'])
    await a11yAudit()
  })
})
