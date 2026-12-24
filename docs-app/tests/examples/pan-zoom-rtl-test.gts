import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { PanZoomHarness } from '@ember-joinery/test-support'
import PanZoomRtl from 'docs-app/examples/pan-zoom-rtl'

module('Example | pan-zoom-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left: the toolbar starts on the right, and the arrows pan the way they point', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><PanZoomRtl /></DirectionProvider>
      </template>,
    )
    const plan = new PanZoomHarness('plan')
    assert.strictEqual(plan.label, 'مخطط الطابق')
    const first = plan.button('zoom-out').getBoundingClientRect()
    const last = plan.button('reset').getBoundingClientRect()
    assert.true(first.left > last.left, 'the first button is on the right')
    await plan.press('ArrowLeft')
    assert.deepEqual(plan.state, { x: 40, y: 0, zoom: 1 }, 'left shows more of the left')
    await a11yAudit()
  })
})
