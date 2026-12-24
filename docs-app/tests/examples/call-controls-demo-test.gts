import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CallControlsHarness, setupFakeCamera } from '@ember-joinery/test-support'
import CallControlsDemo from 'docs-app/examples/call-controls-demo'

module('Example | call-controls-demo', function (hooks) {
  setupRenderingTest(hooks)
  const fake = setupFakeCamera(hooks, {
    devices: [
      { deviceId: 'front', label: 'Front camera' },
      { deviceId: 'back', label: 'Back camera' },
      { deviceId: 'mic', label: 'Microphone', kind: 'audioinput' },
    ],
  })

  test('it joins, mutes, switches the camera and leaves', async function (assert) {
    await render(<template><CallControlsDemo /></template>)
    await click('button')
    const call = new CallControlsHarness()
    assert.deepEqual(call.controls, ['Camera', 'Microphone', 'Leave'])
    await call.toggleMicrophone()
    assert.false(call.microphoneOn)
    await call.chooseCamera('back')
    assert.deepEqual(fake.requests.at(-1)!.video, { deviceId: { exact: 'back' } })
    assert.strictEqual(call.cameraMenu!.value, 'back')
    await a11yAudit()
    await call.leave()
    assert.dom('[role="status"]').hasText('You left the call.')
    assert.true(fake.allStopped)
  })
})
