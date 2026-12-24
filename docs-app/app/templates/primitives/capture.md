# Capture

The life cycle of a device camera, as a Switchyard state chart. It has no styles. The styled
[Camera Capture](/components/camera-capture.md) uses it.

<Example @name="capture-headless" @title="A camera of your own" />

## Usage

```gts
import { captureMachine, photoOf, srcObject } from '@ember-joinery/primitives/capture'

export default class Scanner extends Component {
  capture = captureMachine(this, { mediaDevices: () => navigator.mediaDevices })

  open = () => this.capture.open()

  <template>
    <button type="button" {{on "click" this.open}}>Open the camera</button>
    {{#if this.capture.stream}}
      <video muted playsinline {{srcObject this.capture.stream}}></video>
    {{/if}}
  </template>
}
```

- `captureMachine(owner, host)` starts a `CaptureMachine`. Destroying `owner` stops the machine
  and the camera.
- Call `open()` only from a user action. The machine calls `getUserMedia` in `requesting`.
- `srcObject` shows a stream in a `<video>`. It does not stop the stream.
- `photoOf(video)` draws the video's frame to a canvas, and resolves with a JPEG `Blob`.
  `settled()` waits for it.

## States

| State        | What it means                                                           |
| ------------ | ----------------------------------------------------------------------- |
| `idle`       | No stream. Nothing asked for the camera yet, or it was closed.          |
| `requesting` | `getUserMedia` waits. The browser shows its permission prompt.          |
| `live`       | The preview runs.                                                       |
| `recording`  | A `MediaRecorder` records the stream.                                   |
| `captured`   | A photo is taken. The stream still runs, for a retake.                  |
| `denied`     | The user or the browser blocked the camera (`NotAllowedError`).         |
| `no-device`  | No camera, or none that fits (`NotFoundError`, `OverconstrainedError`). |

## API

| Member                                             | What it does                                                 |
| -------------------------------------------------- | ------------------------------------------------------------ |
| `open()`                                           | `idle`, `denied` or `no-device` to `requesting`              |
| `switchCamera(deviceId?)`                          | Opens that camera, the next camera, or the other facing mode |
| `captured(photo)`, `retake()`                      | `live` to `captured`, and back                               |
| `record()`, `stopRecording()`                      | `live` to `recording`, and back                              |
| `closeCamera()`                                    | Stops the camera, and goes to `idle`                         |
| `setZoom(value)`, `setTorch(on)`                   | Zoom and light, only when the camera reports them            |
| `stream`, `cameras`, `devices`                     | The open stream, and what `enumerateDevices` lists           |
| `capabilities`                                     | `{ zoom: { min, max, step } \| undefined, torch: boolean }`  |
| `facingMode`, `deviceId`, `zoom`, `torch`, `photo` | What it uses and shows now                                   |

The module also exports `failureOf(error)`, `capabilitiesOf(track)`, `canRecord()` and
`listDevices(mediaDevices, kind?)`. `settled()` waits for `listDevices`.

The host is `{ mediaDevices(), audio?(), recorded?(video) }`. `audio()` asks for the microphone
too. `recorded(video)` gets each recording.

## Keyboard interactions

The machine has no keys. Give each action a button.

## Testing

`setupFakeCamera(hooks)` from `@ember-joinery/test-support` gives the browser a camera that the
test controls (see [Camera Capture](/components/camera-capture.md#testing)).
