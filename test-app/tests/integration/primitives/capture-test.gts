import { module, test } from 'qunit'
import { setupTest } from 'test-app/tests/helpers'
import { settled } from '@ember/test-helpers'
import { destroy } from '@ember/destroyable'
import {
  captureMachine,
  capabilitiesOf,
  CaptureState,
  failureOf,
} from '@ember-joinery/primitives/capture'
import { setupFakeCamera } from '@ember-joinery/test-support'

const host = () => ({ mediaDevices: () => navigator.mediaDevices })

module('Integration | primitives | capture', function (hooks) {
  setupTest(hooks)

  test('failureOf sorts the errors of getUserMedia', function (assert) {
    assert.strictEqual(failureOf(new DOMException('', 'NotAllowedError')), 'denied')
    assert.strictEqual(failureOf(new DOMException('', 'SecurityError')), 'denied')
    assert.strictEqual(failureOf(new DOMException('', 'NotFoundError')), 'no-device')
    assert.strictEqual(failureOf(new DOMException('', 'OverconstrainedError')), 'no-device')
    assert.strictEqual(failureOf(new Error('?')), 'no-device')
  })

  test('capabilitiesOf reads zoom and torch only when the track has them', function (assert) {
    const track = (capabilities: object) =>
      ({ getCapabilities: () => capabilities }) as unknown as MediaStreamTrack
    assert.deepEqual(capabilitiesOf(undefined), { zoom: undefined, torch: false })
    assert.deepEqual(capabilitiesOf(track({})), { zoom: undefined, torch: false })
    assert.deepEqual(capabilitiesOf(track({ zoom: { min: 1, max: 3 }, torch: true })), {
      zoom: { min: 1, max: 3, step: 0.1 },
      torch: true,
    })
    assert.deepEqual(
      capabilitiesOf(track({ zoom: { min: 1, max: 1 } })).zoom,
      undefined,
      'a range of one value is no zoom',
    )
  })

  module('with a camera', function (hooks) {
    const fake = setupFakeCamera(hooks, {
      devices: [
        { deviceId: 'a', label: 'A' },
        { deviceId: 'b', label: 'B' },
        { deviceId: 'mic', label: 'Mic', kind: 'audioinput' },
      ],
    })

    test('Idle → Requesting → Live, then Captured and back', async function (assert) {
      const owner = {}
      const capture = captureMachine(owner, host())
      assert.strictEqual(capture.state, CaptureState.Idle)
      capture.open()
      assert.strictEqual(capture.state, CaptureState.Requesting)
      await settled()
      assert.strictEqual(capture.state, CaptureState.Live)
      assert.ok(capture.stream)
      assert.deepEqual(
        capture.cameras.map(camera => camera.deviceId),
        ['a', 'b'],
      )
      capture.captured(new Blob(['x']))
      assert.strictEqual(capture.state, CaptureState.Captured)
      capture.retake()
      assert.strictEqual(capture.state, CaptureState.Live)
      assert.strictEqual(capture.photo, null)
      destroy(owner)
      await settled() // destructors run on the run loop, not at once
      assert.true(fake.allStopped, 'destroying the owner stops the camera')
    })

    test('switchCamera cycles the cameras, and stops the old stream', async function (assert) {
      const capture = captureMachine({}, host())
      capture.open()
      await settled()
      capture.switchCamera()
      await settled()
      assert.deepEqual(fake.requests[1]!.video, { deviceId: { exact: 'b' } })
      assert.strictEqual(fake.streams[0]!.getTracks()[0]!.readyState, 'ended')
      capture.switchCamera('a')
      await settled()
      assert.deepEqual(fake.requests[2]!.video, { deviceId: { exact: 'a' } })
      capture.closeCamera()
      assert.strictEqual(capture.state, CaptureState.Idle)
      assert.true(fake.allStopped)
    })

    test('NotAllowedError is Denied; NotFoundError is NoDevice', async function (assert) {
      const capture = captureMachine({}, host())
      fake.fail = 'NotAllowedError'
      capture.open()
      await settled()
      assert.strictEqual(capture.state, CaptureState.Denied)
      assert.strictEqual(capture.failure, 'denied')
      fake.fail = 'NotFoundError'
      capture.open()
      await settled()
      assert.strictEqual(capture.state, CaptureState.NoDevice)
      fake.fail = undefined
      capture.open()
      await settled()
      assert.strictEqual(capture.state, CaptureState.Live)
    })
  })

  test('with no camera API, it is NoDevice', async function (assert) {
    const capture = captureMachine({}, { mediaDevices: () => undefined })
    capture.open()
    await settled()
    assert.strictEqual(capture.state, CaptureState.NoDevice)
  })
})
