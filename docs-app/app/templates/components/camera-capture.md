# Camera Capture

Shows the device camera, takes a photo, and records a video.

shadcn/ui has no camera component. This is Joinery's own, on the primitives'
[Capture](/primitives/capture.md). It uses the browser's camera API (`getUserMedia`) only.

<Example @name="camera-capture-demo" @title="Camera Capture" />

## Installation

```bash
pnpm add @ember-joinery/ember
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add camera-capture
```

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { CameraCapture } from '@ember-joinery/ember'
```

## Usage

```gts
import { CameraCapture } from '@ember-joinery/ember'

<template><CameraCapture @onCapture={{this.savePhoto}} @onFile={{this.saveFile}} /></template>
```

- The component asks for the camera only when the user presses "Start camera". The browser
  shows its permission prompt then.
- A photo is the frame that the preview shows, as a JPEG `Blob`.
- "Switch camera" shows only when the browser lists more than one camera.
- The zoom slider and the light toggle show only when the camera reports them.
- "Turn off camera" stops the camera. Removing the component also stops it.

The browser gives the camera only to a secure page (`https:` or `localhost`).

## Record a video

Give `@onRecord` to get each recording. "Record" starts a `MediaRecorder` on the camera's
stream. "Stop recording" stops it, and `@onRecord` gets the video as a `Blob`. Give
`@audio={{true}}` to ask for the microphone too, so that the video has sound.

<Example @name="camera-capture-record" @title="Record a video" />

The "Record" button shows only where the browser has `MediaRecorder`.

## When the camera is blocked or missing

When the user or the browser blocks the camera, the component tells the user how to allow it.
When there is no camera, it says so. In both states, it offers "Try again". With `@onFile`, it
also offers "Choose a file", which opens the file picker.

| Error from `getUserMedia`                       | State       |
| ----------------------------------------------- | ----------- |
| `NotAllowedError`, `SecurityError`              | `denied`    |
| `NotFoundError`, `OverconstrainedError`, others | `no-device` |
| No camera API in the browser                    | `no-device` |

## RTL

The controls and the arrow keys follow the text direction. Inside an element with `dir="rtl"`,
the first control is on the right, and the left arrow moves to the next control.

<Example @name="camera-capture-rtl" @title="RTL" @dir="rtl" />

## API Reference

### CameraCapture

| Argument      | Type                      | Default   | What it does                                                |
| ------------- | ------------------------- | --------- | ----------------------------------------------------------- |
| `@facingMode` | `'user' \| 'environment'` | `user`    | The camera to ask for first: the front or the back one      |
| `@onCapture`  | `(photo: Blob) => void`   |           | Called with each photo, as a JPEG `Blob`                    |
| `@onRecord`   | `(video: Blob) => void`   |           | Called with each recording when it stops                    |
| `@audio`      | `boolean`                 | `false`   | Asks for the microphone too, for sound in a recording       |
| `@onFile`     | `(file: File) => void`    |           | Called with the chosen file. Without it, no file is offered |
| `@accept`     | `string`                  | `image/*` | The files that "Choose a file" takes                        |
| `@name`       | `string`                  |           | Its name, for `CameraCaptureHarness` (`data-test-jn-name`)  |

Attributes go on the root `<div>`, which is a `region` named "Camera".

### Data attributes

| Attribute           | Value                                                                        |
| ------------------- | ---------------------------------------------------------------------------- |
| `class`             | `jn-camera-capture`                                                          |
| `data-slot`         | `camera-capture`                                                             |
| `data-state`        | `idle`, `requesting`, `live`, `recording`, `captured`, `denied`, `no-device` |
| `data-test-jn`      | `camera-capture`                                                             |
| `data-test-jn-name` | its `@name`                                                                  |

### Built-in strings

Each string is a message in `messages.ts`, with an id that starts with
`joinery.camera-capture.`. Translate them as [Translation](/primitives/i18n.md) tells.

## Keyboard interactions

The controls are a WAI-ARIA [toolbar](https://www.w3.org/WAI/ARIA/apg/patterns/toolbar/).

| Key                       | What it does                                           |
| ------------------------- | ------------------------------------------------------ |
| `Tab`                     | Moves focus into the controls, then to the zoom slider |
| `ArrowRight`, `ArrowLeft` | Moves to the next or the previous control              |
| `Home`, `End`             | Moves to the first or the last control                 |
| `Enter`, `Space`          | Presses the control                                    |

The zoom slider has the keys of a [Slider](/components/slider.md).

## Accessibility

- The root is a `region` named "Camera". The controls are a `toolbar` named "Camera controls".
- The light is a toggle button with `aria-pressed`.
- The waiting state and the "Recording" label are a `status`. The blocked and missing states are an `alert`.
- The photo has the alt text "The photo you took". The preview is a muted `<video>`.
- The preview is muted, also when `@audio` records sound.

## Testing

Use `setupFakeCamera(hooks)` from `@ember-joinery/test-support` to give the browser a camera
that the test controls. Its stream is a canvas's `captureStream()`, so the test runs in headless
Chrome. `CameraCaptureHarness` drives the component:

```ts
import { CameraCaptureHarness, setupFakeCamera } from '@ember-joinery/test-support'

const fake = setupFakeCamera(hooks, { devices: [{ deviceId: 'back', label: 'Back' }] })

const camera = new CameraCaptureHarness()
await camera.start()
await camera.takePhoto()
assert.true(camera.hasPhoto)

fake.fail = 'NotAllowedError' // the next request is blocked
```

| Member                        | What it is                                                                                                                       |
| ----------------------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| `state`                       | Its `data-state`                                                                                                                 |
| `label`                       | Its accessible name                                                                                                              |
| `toolbar`                     | The `ToolbarHarness` of its controls                                                                                             |
| `controls`                    | The name of each control, in order                                                                                               |
| `control(name)`               | A control by its part: `start`, `take-photo`, `record`, `stop`, `retake`, `switch`, `torch`, `close`, `try-again`, `choose-file` |
| `hasControl(name)`            | Whether it shows that control                                                                                                    |
| `video`, `isPreviewing`       | The preview, and whether it shows a stream                                                                                       |
| `photo`, `hasPhoto`           | The photo `<img>`, and whether it shows one                                                                                      |
| `message`                     | The text of the blocked or missing message                                                                                       |
| `zoom`                        | The `SliderHarness` of the zoom, or `null`                                                                                       |
| `start()`, `tryAgain()`       | Press the button, then wait for the camera                                                                                       |
| `takePhoto()`, `retake()`     | Take a photo and wait for it, or go back to the preview                                                                          |
| `record()`, `stopRecording()` | Start or stop a recording. `settled()` waits for the video                                                                       |
| `isRecording`                 | Whether it shows the "Recording" status                                                                                          |
| `switchCamera()`              | Switch, then wait for the other camera                                                                                           |
| `toggleTorch()`, `turnOff()`  | Press the light, or turn the camera off                                                                                          |
| `chooseFile(file)`            | Choose a file, as the file picker does                                                                                           |

`setupFakeCamera(hooks, options)` takes `devices`, `fail` (`NotAllowedError`, `NotFoundError`
or `OverconstrainedError`), `capabilities` (for example `{ zoom: { min: 1, max: 4 }, torch:
true }`), `width` and `height`. It returns `requests`, `streams`, `applied`, `devices`, `fail`
and `allStopped`. It puts back the browser's own camera API after each test.

## Upstream

shadcn/ui has no camera component, so there is no upstream source and no parity map. The
Camera Controls PRD (`docs/prd/2026-12-08-camera-controls`) records this as decision DEC-1.
