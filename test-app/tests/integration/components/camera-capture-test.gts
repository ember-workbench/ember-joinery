import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { CameraCapture } from '@ember-joinery/ember'
import { CameraCaptureHarness, setupFakeCamera } from '@ember-joinery/test-support'

const FRONT = { deviceId: 'front', label: 'Front camera' }
const BACK = { deviceId: 'back', label: 'Back camera' }

module('Integration | components | camera-capture', function (hooks) {
  setupRenderingTest(hooks)

  module('with a camera', function (hooks) {
    const fake = setupFakeCamera(hooks, { devices: [FRONT, BACK] })

    test('it asks for the camera only when the user starts it', async function (assert) {
      await render(<template><CameraCapture @name="avatar" class="mine" /></template>)
      const camera = new CameraCaptureHarness('avatar')
      assert
        .dom(camera.element)
        .hasClass('jn-camera-capture')
        .hasClass('mine')
        .hasAttribute('role', 'region')
        .hasAttribute('data-slot', 'camera-capture')
      assert.strictEqual(camera.label, 'Camera')
      assert.strictEqual(camera.state, 'idle')
      assert.strictEqual(fake.requests.length, 0, 'no getUserMedia before a user action')
      assert.deepEqual(camera.controls, ['Start camera'])
      await a11yAudit()

      await camera.start()
      assert.strictEqual(fake.requests.length, 1)
      assert.deepEqual(fake.requests[0]!.video, { facingMode: 'user' })
      assert.strictEqual(camera.state, 'live')
      assert.true(camera.isPreviewing, 'the preview shows the stream')
      assert.deepEqual(camera.controls, [
        'Take photo',
        'Record',
        'Switch camera',
        'Turn off camera',
      ])
      await a11yAudit()
    })

    test('@facingMode chooses the camera to ask for', async function (assert) {
      await render(<template><CameraCapture @name="scan" @facingMode="environment" /></template>)
      await new CameraCaptureHarness('scan').start()
      assert.deepEqual(fake.requests[0]!.video, { facingMode: 'environment' })
    })

    test('it takes a photo from the preview, and retakes it', async function (assert) {
      const photos: Blob[] = []
      const onCapture = (photo: Blob) => photos.push(photo)
      await render(<template><CameraCapture @name="avatar" @onCapture={{onCapture}} /></template>)
      const camera = new CameraCaptureHarness('avatar')
      await camera.start()
      await camera.takePhoto()
      assert.strictEqual(camera.state, 'captured')
      assert.strictEqual(photos.length, 1)
      assert.strictEqual(photos[0]!.type, 'image/jpeg')
      assert.true(photos[0]!.size > 0)
      assert.true(camera.hasPhoto)
      assert.dom(camera.photo).hasAttribute('alt', 'The photo you took')
      assert.true(camera.photo!.src.startsWith('blob:'))
      assert.false(camera.isPreviewing, 'the photo replaces the preview')
      await a11yAudit()

      await camera.retake()
      assert.strictEqual(camera.state, 'live')
      assert.false(camera.hasPhoto)
      assert.true(camera.isPreviewing)
    })

    test('it switches to the next camera', async function (assert) {
      await render(<template><CameraCapture @name="avatar" /></template>)
      const camera = new CameraCaptureHarness('avatar')
      await camera.start()
      await camera.switchCamera()
      assert.strictEqual(camera.state, 'live')
      assert.deepEqual(fake.requests[1]!.video, { deviceId: { exact: 'back' } })
      assert.strictEqual(
        fake.streams[0]!.getVideoTracks()[0]!.readyState,
        'ended',
        'the old camera stops',
      )
    })

    test('turning it off, or removing it, stops the camera', async function (assert) {
      await render(<template><CameraCapture @name="avatar" /></template>)
      const camera = new CameraCaptureHarness('avatar')
      await camera.start()
      await camera.turnOff()
      assert.strictEqual(camera.state, 'idle')
      assert.true(fake.allStopped)
      assert.strictEqual(camera.video, null)
    })

    test('its controls are a toolbar: one tab stop, and the arrow keys move', async function (assert) {
      await render(<template><CameraCapture @name="avatar" /></template>)
      const camera = new CameraCaptureHarness('avatar')
      await camera.start()
      const toolbar = camera.toolbar
      assert.strictEqual(toolbar.label, 'Camera controls')
      await toolbar.focus()
      assert.strictEqual(toolbar.focusedLabel, 'Take photo')
      await toolbar.press('ArrowRight')
      assert.strictEqual(toolbar.focusedLabel, 'Record')
      await toolbar.press('End')
      assert.strictEqual(toolbar.focusedLabel, 'Turn off camera')
      await toolbar.press('Home')
      assert.strictEqual(toolbar.focusedLabel, 'Take photo')
      await toolbar.press('ArrowLeft')
      assert.strictEqual(toolbar.focusedLabel, 'Turn off camera', 'it wraps round')
    })

    test('right to left, the arrows follow the text', async function (assert) {
      await render(
        <template>
          <DirectionProvider @dir="rtl">
            <div dir="rtl"><CameraCapture @name="avatar" /></div>
          </DirectionProvider>
        </template>,
      )
      const camera = new CameraCaptureHarness('avatar')
      await camera.start()
      await camera.toolbar.focus()
      await camera.toolbar.press('ArrowLeft')
      assert.strictEqual(camera.toolbar.focusedLabel, 'Record')
    })
  })

  module('with zoom and a light', function (hooks) {
    const fake = setupFakeCamera(hooks, {
      capabilities: { zoom: { min: 1, max: 4, step: 0.5 }, torch: true },
    })

    test('it shows zoom and a light only when the camera has them', async function (assert) {
      await render(<template><CameraCapture @name="scan" /></template>)
      const camera = new CameraCaptureHarness('scan')
      await camera.start()
      assert.deepEqual(camera.controls, ['Take photo', 'Record', 'Light', 'Turn off camera'])
      const zoom = camera.zoom!
      assert.deepEqual([zoom.min, zoom.max, zoom.value], [1, 4, [1]])
      assert.deepEqual(zoom.labels, ['Zoom'])
      await zoom.focus()
      await zoom.press('ArrowRight')
      assert.deepEqual(fake.applied.at(-1) as unknown, { advanced: [{ zoom: 1.5 }] })

      await camera.toggleTorch()
      assert.dom(camera.control('torch')).hasAttribute('aria-pressed', 'true')
      assert.deepEqual(fake.applied.at(-1) as unknown, { advanced: [{ torch: true }] })
      await a11yAudit()
    })
  })

  module('without zoom or a light', function (hooks) {
    setupFakeCamera(hooks)

    test('it shows neither, and no switch for one camera', async function (assert) {
      await render(<template><CameraCapture @name="scan" /></template>)
      const camera = new CameraCaptureHarness('scan')
      await camera.start()
      assert.strictEqual(camera.zoom, null)
      assert.false(camera.hasControl('torch'))
      assert.false(camera.hasControl('switch'))
    })
  })

  module('recording', function (hooks) {
    const fake = setupFakeCamera(hooks)

    test('it records, and reports the video when it stops', async function (assert) {
      const videos: Blob[] = []
      const onRecord = (video: Blob) => videos.push(video)
      await render(<template><CameraCapture @name="clip" @onRecord={{onRecord}} /></template>)
      const camera = new CameraCaptureHarness('clip')
      await camera.start()
      assert.deepEqual(fake.requests[0]!.audio, false, 'no microphone without @audio')
      await camera.record()
      assert.strictEqual(camera.state, 'recording')
      assert.true(camera.isRecording)
      assert.deepEqual(camera.controls, ['Stop recording', 'Turn off camera'])
      assert.dom(camera.part('recording')).hasAttribute('role', 'status').hasText('Recording')
      await a11yAudit()

      await new Promise(resolve => setTimeout(resolve, 300))
      await camera.stopRecording()
      assert.strictEqual(camera.state, 'live')
      assert.false(camera.isRecording)
      assert.strictEqual(videos.length, 1, 'settled() waits for the recording')
      assert.true(videos[0]!.type.startsWith('video/'), videos[0]!.type)
    })

    test('@audio asks for the microphone too', async function (assert) {
      await render(<template><CameraCapture @name="clip" @audio={{true}} /></template>)
      const camera = new CameraCaptureHarness('clip')
      await camera.start()
      assert.true(fake.requests[0]!.audio)
      assert.strictEqual(fake.streams[0]!.getAudioTracks().length, 1)
    })

    test('without MediaRecorder, there is no Record button', async function (assert) {
      const original = Object.getOwnPropertyDescriptor(globalThis, 'MediaRecorder')!
      Object.defineProperty(globalThis, 'MediaRecorder', {
        configurable: true,
        writable: true,
        value: undefined,
      })
      try {
        await render(<template><CameraCapture @name="clip" /></template>)
        const camera = new CameraCaptureHarness('clip')
        await camera.start()
        assert.false(camera.hasControl('record'))
        assert.deepEqual(camera.controls, ['Take photo', 'Turn off camera'])
      } finally {
        Object.defineProperty(globalThis, 'MediaRecorder', original)
      }
    })
  })

  module('blocked', function (hooks) {
    const fake = setupFakeCamera(hooks, { fail: 'NotAllowedError' })

    test('it tells how to allow the camera, and offers a file', async function (assert) {
      const files: File[] = []
      const onFile = (file: File) => files.push(file)
      await render(<template><CameraCapture @name="avatar" @onFile={{onFile}} /></template>)
      const camera = new CameraCaptureHarness('avatar')
      await camera.start()
      assert.strictEqual(camera.state, 'denied')
      assert.strictEqual(
        camera.message,
        'Camera access is blocked Allow the camera in the settings of your browser for this site. Then try again.',
      )
      assert.deepEqual(camera.controls, ['Try again', 'Choose a file'])
      assert.dom(camera.part('denied')).hasAttribute('role', 'alert')
      await a11yAudit()

      const file = new File(['x'], 'me.png', { type: 'image/png' })
      await camera.chooseFile(file)
      assert.deepEqual(files, [file])

      fake.fail = undefined
      await camera.tryAgain()
      assert.strictEqual(camera.state, 'live')
    })

    test('without @onFile it offers no file', async function (assert) {
      await render(<template><CameraCapture @name="avatar" /></template>)
      const camera = new CameraCaptureHarness('avatar')
      await camera.start()
      assert.deepEqual(camera.controls, ['Try again'])
      assert.strictEqual(camera.queryPart('file'), null)
    })
  })

  module('with no camera', function (hooks) {
    setupFakeCamera(hooks, { fail: 'NotFoundError' })

    test('NotFoundError: it says there is no camera, and offers a file', async function (assert) {
      const onFile = () => {}
      await render(<template><CameraCapture @name="avatar" @onFile={{onFile}} /></template>)
      const camera = new CameraCaptureHarness('avatar')
      await camera.start()
      assert.strictEqual(camera.state, 'no-device')
      assert.strictEqual(
        camera.message,
        'No camera found Connect a camera, then try again. You can also choose a file.',
      )
      assert.deepEqual(camera.controls, ['Try again', 'Choose a file'])
      await a11yAudit()
    })
  })

  module('with a camera that does not fit', function (hooks) {
    setupFakeCamera(hooks, { fail: 'OverconstrainedError' })

    test('OverconstrainedError is no camera too', async function (assert) {
      await render(<template><CameraCapture @name="avatar" /></template>)
      const camera = new CameraCaptureHarness('avatar')
      await camera.start()
      assert.strictEqual(camera.state, 'no-device')
    })
  })
})
