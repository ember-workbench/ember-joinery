import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { CameraControlsHarness } from '@ember-joinery/test-support'
import CameraControlsRtl from 'docs-app/examples/camera-controls-rtl'

module('Example | camera-controls-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left: the toolbar starts on the right, and the arrows turn the way they point', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><CameraControlsRtl /></DirectionProvider>
      </template>,
    )
    const model = new CameraControlsHarness('model')
    assert.dom(model.preset('top')).hasText('أعلى')
    const first = model.button('orbit-left').getBoundingClientRect()
    const last = model.button('reset').getBoundingClientRect()
    assert.true(first.left > last.left, 'the first button is on the right')
    await model.press('ArrowLeft')
    assert.strictEqual(model.state.azimuth, 15)
    await a11yAudit()
  })
})
