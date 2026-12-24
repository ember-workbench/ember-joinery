import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { PanZoomHarness } from '@ember-joinery/test-support'
import PanZoomDemo from 'docs-app/examples/pan-zoom-demo'

module('Example | pan-zoom-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a floor plan that the keys, the toolbar and the wheel move', async function (assert) {
    await render(<template><PanZoomDemo /></template>)
    const plan = new PanZoomHarness('plan')
    assert.strictEqual(plan.label, 'Floor plan')
    assert.strictEqual(plan.zoomLevel, 'Zoom 100%')
    await plan.press('ArrowRight')
    assert.deepEqual(plan.state, { x: -40, y: 0, zoom: 1 })
    await plan.clickButton('zoom-in')
    assert.strictEqual(plan.zoomLevel, 'Zoom 125%')
    await plan.clickButton('fit')
    assert.true(plan.zoom < 1, `the plan fits the view (${plan.zoom})`)
    await plan.clickButton('reset')
    assert.deepEqual(plan.state, { x: 0, y: 0, zoom: 1 })
    await plan.wheel(-100)
    assert.true(plan.zoom > 1)
    await a11yAudit()
  })
})
