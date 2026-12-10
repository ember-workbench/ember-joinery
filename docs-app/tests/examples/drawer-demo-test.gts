import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import DrawerDemo from 'docs-app/examples/drawer-demo'
import { GoalDrawer } from 'docs-app/tests/helpers/harnesses/examples/drawer-demo'

module('Example | drawer-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a drawer from the bottom that moves a daily goal over a bar chart', async function () {
    await render(<template><DrawerDemo /></template>)
    const drawer = new GoalDrawer()
    await drawer.textOf('trigger').should.equal('Open Drawer')
    await drawer.open()
    await drawer.read('direction').should.equal('bottom')
    await drawer.read('label').should.equal('Move Goal')
    await drawer.read('descriptionText').should.equal('Set your daily activity goal.')
    drawer.finishAnimations()

    const chart = drawer.find(ChartHarness)
    const [bars] = chart.series
    await the(bars!.type).should.equal('bar')
    await the(bars!.key).should.equal('goal')
    // a bar for each day
    await the(bars!.points).should.have.length(13)
    await the(bars!.fill).should.equal('var(--chart-1)')
    // the chart fills its 120px box
    await chart.read('height').should.equal(120)
    await a11yAudit()

    await drawer.read('goal').should.equal('350')
    await drawer.button('Decrease').click()
    await drawer.read('goal').should.equal('340')
    for (let i = 0; i < 6; i++) await drawer.button('Increase').click()
    await drawer.read('goal').should.equal('400')
    // it goes no higher than 400
    await drawer.button('Increase').read('isDisabled').should.be.true()
    await drawer.button('Decrease').read('isDisabled').should.be.false()

    await drawer.button('Cancel').click()
    // Cancel closes it
    await drawer.read('isOpen').should.be.false()
    await drawer.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })
})
