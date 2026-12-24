import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CameraCaptureHarness, setupFakeCamera } from '@ember-joinery/test-support'
import CameraCaptureDemo from 'docs-app/examples/camera-capture-demo'

module('Example | camera-capture-demo', function (hooks) {
  setupRenderingTest(hooks)

  module('with a camera', function (hooks) {
    setupFakeCamera(hooks)

    test('it starts the camera, then saves a photo', async function (assert) {
      await render(<template><CameraCaptureDemo /></template>)
      const camera = new CameraCaptureHarness()
      assert.strictEqual(camera.state, 'idle')
      await camera.start()
      assert.strictEqual(camera.state, 'live')
      await camera.takePhoto()
      assert.true(camera.hasPhoto)
      assert.dom('[role="status"]').hasText('Saved a photo (image/jpeg).')
      await a11yAudit()
    })
  })

  module('blocked', function (hooks) {
    setupFakeCamera(hooks, { fail: 'NotAllowedError' })

    test('it saves a file instead', async function (assert) {
      await render(<template><CameraCaptureDemo /></template>)
      const camera = new CameraCaptureHarness()
      await camera.start()
      assert.strictEqual(camera.state, 'denied')
      await camera.chooseFile(new File(['x'], 'me.png', { type: 'image/png' }))
      assert.dom('[role="status"]').hasText('Saved me.png.')
      await a11yAudit()
    })
  })
})
