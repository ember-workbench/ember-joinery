import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CameraControlsHarness } from '@ember-joinery/test-support'
import { hasWebGL } from '@ember-joinery/scene'
import { SceneHarness } from '@ember-joinery/scene/test-support'
import SceneFallback from 'docs-app/examples/scene-fallback'

module('Example | scene-fallback', function (hooks) {
  setupRenderingTest(hooks)

  test('its own fallback text, and the toolbar stays', async function (assert) {
    await render(<template><SceneFallback /></template>)
    const scene = new SceneHarness('engine')
    if (hasWebGL()) {
      assert.true(scene.isAvailable, 'this browser draws it')
    } else {
      assert.strictEqual(
        scene.fallbackText,
        'This browser cannot show the 3D engine. Use the parts list below.',
      )
    }
    const camera = new CameraControlsHarness('engine')
    await camera.clickButton('zoom-in')
    assert.strictEqual(camera.state.distance, 4)
    await a11yAudit()
  })
})
