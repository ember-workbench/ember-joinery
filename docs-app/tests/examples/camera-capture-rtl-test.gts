import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CameraCaptureHarness, setupFakeCamera } from '@ember-joinery/test-support'
import CameraCaptureRtl from 'docs-app/examples/camera-capture-rtl'

module('Example | camera-capture-rtl', function (hooks) {
  setupRenderingTest(hooks)
  const fake = setupFakeCamera(hooks)

  test('right to left, it asks for the back camera', async function (assert) {
    await render(<template><CameraCaptureRtl /></template>)
    const camera = new CameraCaptureHarness()
    await camera.start()
    assert.deepEqual(fake.requests[0]!.video, { facingMode: 'environment' })
    assert.strictEqual(getComputedStyle(camera.element).direction, 'rtl')
    await a11yAudit()
  })
})
