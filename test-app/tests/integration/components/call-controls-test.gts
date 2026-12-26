import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { CallControls } from '@ember-joinery/ember'
import { CallControlsHarness, setupFakeCamera } from '@ember-joinery/test-support'

const DEVICES = [
  { deviceId: 'front', label: 'Front camera' },
  { deviceId: 'back', label: 'Back camera' },
  { deviceId: 'mic', label: 'Built-in microphone', kind: 'audioinput' as const },
  { deviceId: 'headset', label: '', kind: 'audioinput' as const },
]

class Call {
  @tracked stream: MediaStream | null = null
}

module('Integration | components | call-controls', function (hooks) {
  setupRenderingTest(hooks)
  const fake = setupFakeCamera(hooks, { devices: DEVICES })

  const open = () => navigator.mediaDevices.getUserMedia({ video: true, audio: true })

  test('it turns the tracks of the stream on and off', async function (assert) {
    const stream = await open()
    await render(<template><CallControls @name="call" @stream={{stream}} class="mine" /></template>)
    const call = new CallControlsHarness('call')
    assert.dom(call.element).hasClass('jn-call-controls').hasClass('mine')
    assert.strictEqual(call.toolbar.label, 'Call controls')
    assert.deepEqual(call.controls, ['Camera', 'Microphone'])
    assert.true(call.cameraOn)
    assert.true(call.microphoneOn)
    await a11yAudit()

    await call.toggleCamera()
    assert.false(call.cameraOn)
    assert.dom(call.camera!.element).hasAttribute('aria-pressed', 'false')
    assert.false(stream.getVideoTracks()[0]!.enabled)
    assert.true(stream.getAudioTracks()[0]!.enabled)

    await call.toggleMicrophone()
    assert.false(call.microphoneOn)
    assert.false(stream.getAudioTracks()[0]!.enabled)

    await call.toggleCamera()
    assert.true(stream.getVideoTracks()[0]!.enabled)
    await a11yAudit()
  })

  test('its device menus list the devices, and report a choice', async function (assert) {
    const stream = await open()
    const changes: string[] = []
    const onDeviceChange = (kind: string, deviceId: string) => changes.push(`${kind}:${deviceId}`)
    await render(
      <template>
        <CallControls @name="call" @stream={{stream}} @onDeviceChange={{onDeviceChange}} />
      </template>,
    )
    const call = new CallControlsHarness('call')
    const cameras = call.cameraMenu!
    assert.strictEqual(cameras.label, 'Choose a camera')
    assert.deepEqual(cameras.options, ['front', 'back'])
    assert.strictEqual(cameras.value, 'front', 'the camera of the stream')
    const microphones = call.microphoneMenu!
    assert.strictEqual(microphones.label, 'Choose a microphone')
    assert.deepEqual(microphones.optionTexts, ['Built-in microphone', 'Device 2'])

    await call.chooseCamera('back')
    await call.chooseMicrophone('headset')
    assert.deepEqual(changes, ['videoinput:back', 'audioinput:headset'])
    assert.strictEqual(fake.requests.length, 1, 'it opens no stream itself')
    await a11yAudit()
  })

  test('the devices get their names when the stream arrives', async function (assert) {
    // The browser hides the ids and the labels until the user allows a device.
    fake.devices = [{ deviceId: '', label: '' }]
    const call = new Call()
    await render(<template><CallControls @name="call" @stream={{call.stream}} /></template>)
    const controls = new CallControlsHarness('call')
    assert.deepEqual(controls.cameraMenu!.optionTexts, ['Device 1'])

    fake.devices = DEVICES
    call.stream = await open()
    await settled()
    assert.deepEqual(controls.cameraMenu!.optionTexts, ['Front camera', 'Back camera'])
    assert.strictEqual(controls.cameraMenu!.value, 'front')
  })

  test('"Leave" shows with @onLeave', async function (assert) {
    const stream = await open()
    let left = 0
    const onLeave = () => left++
    await render(
      <template><CallControls @name="call" @stream={{stream}} @onLeave={{onLeave}} /></template>,
    )
    const call = new CallControlsHarness('call')
    assert.deepEqual(call.controls, ['Camera', 'Microphone', 'Leave'])
    await call.leave()
    assert.strictEqual(left, 1)
    await a11yAudit()
  })

  test('a stream with no audio has no microphone toggle', async function (assert) {
    const stream = await navigator.mediaDevices.getUserMedia({ video: true })
    await render(<template><CallControls @name="call" @stream={{stream}} /></template>)
    const call = new CallControlsHarness('call')
    assert.deepEqual(call.controls, ['Camera'])
    assert.strictEqual(call.microphone, null)
  })

  test('its buttons are a toolbar: one tab stop, and the arrow keys move', async function (assert) {
    const stream = await open()
    const onLeave = () => {}
    await render(
      <template><CallControls @name="call" @stream={{stream}} @onLeave={{onLeave}} /></template>,
    )
    const toolbar = new CallControlsHarness('call').toolbar
    await toolbar.focus()
    assert.strictEqual(toolbar.focusedLabel, 'Camera')
    await toolbar.press('ArrowRight')
    assert.strictEqual(toolbar.focusedLabel, 'Microphone')
    await toolbar.press('End')
    assert.strictEqual(toolbar.focusedLabel, 'Leave')
    await toolbar.press('ArrowRight')
    assert.strictEqual(toolbar.focusedLabel, 'Camera', 'it wraps round')
  })

  test('right to left, the arrows follow the text', async function (assert) {
    const stream = await open()
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div dir="rtl"><CallControls @name="call" @stream={{stream}} /></div>
        </DirectionProvider>
      </template>,
    )
    const toolbar = new CallControlsHarness('call').toolbar
    await toolbar.focus()
    await toolbar.press('ArrowLeft')
    assert.strictEqual(toolbar.focusedLabel, 'Microphone')
    await a11yAudit()
  })
})
