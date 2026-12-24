import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CameraControlsHarness } from '@ember-joinery/test-support'
import CameraControlsPresets from 'docs-app/examples/camera-controls-presets'

module('Example | camera-controls-presets', function (hooks) {
  setupRenderingTest(hooks)

  test('its own views, its own limits, and the app owns the state', async function (assert) {
    await render(<template><CameraControlsPresets /></template>)
    const building = new CameraControlsHarness('building')
    assert.deepEqual(building.presets, ['front', 'back', 'overview'])
    await building.choosePreset('overview')
    assert.dom('[data-test-state]').hasText('azimuth 45, elevation 35, distance 12')
    await building.choosePreset('back')
    assert.dom('[data-test-state]').hasText('azimuth 180, elevation 0, distance 12')
    await building.press('ArrowDown')
    assert.strictEqual(building.state.elevation, 0, 'it stops at @minElevation')
    for (let i = 0; i < 6; i++) await building.press('-')
    assert.strictEqual(building.state.distance, 20, 'it stops at @maxDistance')
    await a11yAudit()
  })
})
