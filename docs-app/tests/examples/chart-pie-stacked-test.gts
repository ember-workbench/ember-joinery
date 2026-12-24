import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartPieStacked from 'docs-app/examples/chart-pie-stacked'

module('Example | chart-pie-stacked', function (hooks) {
  setupRenderingTest(hooks)

  test('desktop inside, mobile in a ring around it, each month by colour', async function () {
    await render(<template><ChartPieStacked /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Pie Chart - Stacked')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(ChartHarness)
    await the(chart.series.map(series => series.key)).should.eql(['desktop', 'mobile'])
    await the(chart.sectors('mobile').map(sector => sector.getAttribute('fill'))).should.eql([
      'var(--color-january)',
      'var(--color-february)',
      'var(--color-march)',
      'var(--color-april)',
      'var(--color-may)',
    ])

    await chart.hover(1, 'mobile')
    await chart.tooltip!.read('indicator').should.equal('line')
    // the labelFormatter names the pie's data
    await chart.tooltip!.read('label').should.equal('Mobile')
    // nameKey="month"
    await chart.tooltip!.read('names').should.eql(['February'])
    await chart.tooltip!.read('entryValues').should.eql(['200'])
    await chart.hover(0, 'desktop')
    await chart.tooltip!.read('label').should.equal('Desktop')
    await a11yAudit()
  })
})
