import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CameraControlsHarness } from '@ember-joinery/test-support'
import { hasWebGL } from '@ember-joinery/scene'
import { SceneHarness } from '@ember-joinery/scene/test-support'
import SceneDemo from 'docs-app/examples/scene-demo'

module('Example | scene-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a box that the controls turn; with no WebGL, the fallback', async function (assert) {
    await render(<template><SceneDemo /></template>)
    const scene = new SceneHarness('box')
    // The test Chrome has no GPU, so it usually shows the fallback.
    assert.strictEqual(scene.isAvailable, hasWebGL())
    if (!scene.isAvailable) assert.true(scene.fallbackText.startsWith('3D view is not available'))
    const camera = new CameraControlsHarness('box')
    assert.deepEqual(camera.state.target, [0, 0.75, 0])
    await camera.press('ArrowRight')
    assert.strictEqual(camera.state.azimuth, 45)
    await camera.choosePreset('front')
    assert.strictEqual(camera.description, 'Azimuth 0°, elevation 0°, distance 6')
    await a11yAudit()
  })
})
