import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import DrawerRtl from 'docs-app/examples/drawer-rtl'
import { GoalDrawer } from 'docs-app/tests/helpers/harnesses/examples/drawer-rtl'

module('Example | drawer-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, in Arabic, the goal and the chart run from the right', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><DrawerRtl /></DirectionProvider>
      </template>,
    )
    const drawer = new GoalDrawer()
    await drawer.textOf('trigger').should.equal('فتح الدرج')
    await drawer.open()
    await drawer.read('label').should.equal('نقل الهدف')
    await drawer.read('descriptionText').should.equal('حدد هدف نشاطك اليومي.')
    drawer.finishAnimations()
    await drawer.styleOf('content', 'direction').should.equal('rtl')

    const chart = drawer.find(ChartHarness)
    const [bars] = chart.series
    await the(bars!.points).should.have.length(13)
    await the(bars!.fill).should.equal('var(--chart-2)')
    const first = bars!.points[0]!
    const last = bars!.points[12]!
    // the x-axis runs from the right
    await the(first.x > last.x).should.be.true()
    await the(chart.xTicks.length > 0).should.be.true()
    // `the ticks are in Arabic digits (${chart.xTicks.join(' ')})`
    await the(chart.xTicks.every(tick => /^[٠-٩٬]+$/.test(tick))).should.be.true()
    await a11yAudit()

    await drawer.read('goal').should.equal('٣٥٠')
    await drawer.button('زيادة').click()
    await drawer.read('goal').should.equal('٣٦٠')
    await drawer.button('تقليل').click()
    await drawer.button('تقليل').click()
    await drawer.read('goal').should.equal('٣٤٠')

    await drawer.button('إلغاء').click()
    await drawer.read('isOpen').should.be.false()
    await drawer.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })
})
