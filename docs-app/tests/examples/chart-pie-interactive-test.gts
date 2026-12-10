import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, SelectHarness, the } from '@ember-joinery/test-support'
import ChartPieInteractive from 'docs-app/examples/chart-pie-interactive'
import { DonutChart } from 'docs-app/tests/helpers/harnesses/examples/chart-pie-interactive'

module('Example | chart-pie-interactive', function (hooks) {
  setupRenderingTest(hooks)

  test('the Select picks the month the donut rings and shows in its hole', async function () {
    await render(<template><ChartPieInteractive /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Pie Chart - Interactive')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(DonutChart)
    const select = card.find(SelectHarness)
    await select.read('label').should.equal('Select a value')
    await select.read('valueText').should.equal('January')

    // The active month's sector is drawn twice: 10px further out, and a ring 12-25px past it.
    await chart
      .read('sectorNames', 'desktop')
      .should.eql(['january', 'january', 'february', 'march', 'april', 'may'])
    const [active, ring, february] = chart.sectors('desktop')
    // the active sector reaches out
    await the(chart.radius(active!) - chart.radius(february!)).should.equal(10)
    // and the ring past it
    await the(chart.radius(ring!) - chart.radius(february!)).should.equal(25)
    await chart.read('visitors').should.eql(['186', 'Visitors'])

    await select.open()
    await select.read('optionTexts').should.eql(['January', 'February', 'March', 'April', 'May'])
    await a11yAudit()

    await select.pressOption('march')
    await select.read('valueText').should.equal('March')
    // the hole shows March
    await chart.read('visitors').should.eql(['237', 'Visitors'])
    await chart
      .read('sectorNames', 'desktop')
      .should.eql(['january', 'february', 'march', 'march', 'april', 'may'])

    await chart.hover(1)
    await chart.tooltip!.read('names').should.eql(['February'])
    await chart.tooltip!.read('entryValues').should.eql(['305'])
    await a11yAudit()
  })
})
