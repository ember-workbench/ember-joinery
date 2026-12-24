import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartLineDotsColors from 'docs-app/examples/chart-line-dots-colors'

module('Example | chart-line-dots-colors', function (hooks) {
  setupRenderingTest(hooks)

  test("each dot in its browser's colour", async function () {
    await render(<template><ChartLineDotsColors /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Line Chart - Dots Colors')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(ChartHarness)
    const dots = chart.dots('visitors')
    const fills = await Promise.all(dots.map(dot => chart.attributeOf(dot, 'fill')))
    await the(fills).should.eql([
      'var(--color-chrome)',
      'var(--color-safari)',
      'var(--color-firefox)',
      'var(--color-edge)',
      'var(--color-other)',
    ])
    await chart.attributeOf(dots[0]!, 'r').should.equal('5')
    await chart.classesOf(dots[0]!).should.include('recharts-dot')
    await chart.hover(1)
    await chart.tooltip!.read('names').should.eql(['Visitors'])
    await chart.tooltip!.read('entryValues').should.eql(['200'])
    await a11yAudit()
  })
})
