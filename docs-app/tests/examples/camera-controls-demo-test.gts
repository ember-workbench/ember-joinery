import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CameraControlsHarness } from '@ember-joinery/test-support'
import CameraControlsDemo from 'docs-app/examples/camera-controls-demo'

module('Example | camera-controls-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a cube that the keys, the toolbar and a drag turn', async function (assert) {
    await render(<template><CameraControlsDemo /></template>)
    const cube = new CameraControlsHarness('cube')
    assert.strictEqual(cube.label, 'Cube')
    await cube.press('ArrowRight')
    assert.strictEqual(cube.state.azimuth, 45)
    await cube.choosePreset('top')
    assert.strictEqual(cube.state.elevation, 90)
    assert.strictEqual(cube.description, 'Azimuth 0°, elevation 90°, distance 5')
    await cube.clickButton('reset')
    assert.deepEqual(cube.state, { target: [0, 0, 0], azimuth: 30, elevation: 20, distance: 5 })
    await cube.drag(25, 0)
    assert.strictEqual(cube.state.azimuth, 20)
    const transform = cube.view.querySelector<HTMLElement>('[style]')!.style.transform
    assert.true(transform.includes('rotateY(-20deg)'), transform)
    await a11yAudit()
  })
})
