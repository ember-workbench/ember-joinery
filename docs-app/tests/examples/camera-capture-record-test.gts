import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CameraCaptureHarness, setupFakeCamera } from '@ember-joinery/test-support'
import CameraCaptureRecord from 'docs-app/examples/camera-capture-record'

module('Example | camera-capture-record', function (hooks) {
  setupRenderingTest(hooks)
  const fake = setupFakeCamera(hooks)

  test('it records a video with sound, and saves it', async function (assert) {
    await render(<template><CameraCaptureRecord /></template>)
    const camera = new CameraCaptureHarness()
    await camera.start()
    assert.true(fake.requests[0]!.audio)
    await camera.record()
    assert.true(camera.isRecording)
    await new Promise(resolve => setTimeout(resolve, 200))
    await camera.stopRecording()
    assert.dom('[role="status"]:not([data-test-jn-part])').hasText('Saved a video (video/webm).')
    await a11yAudit()
  })
})
