import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartRtl from 'docs-app/examples/chart-rtl'

module('Example | chart-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, January is on the right', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><ChartRtl /></DirectionProvider>
      </template>,
    )
    const chart = new ChartHarness()
    const [january, , , , , june] = chart.categories
    // the x-axis runs from the right
    await the(january! > june!).should.be.true()
    await the(chart.xTicks[0]).should.equal('ينا')
    await chart.legend!.read('labels').should.eql(['سطح المكتب', 'الجوال'])
    await chart.legend!.styleOf('element', 'direction').should.equal('rtl')
    await chart.hover(0)
    const tooltip = chart.tooltip!
    // labelFormatter
    await tooltip.read('label').should.equal('يناير')
    await tooltip.classesOf(tooltip.part('label')).should.include('w-32')
    await a11yAudit()
  })
})
