# Call Controls

Turns the camera and the microphone of a call on and off, and chooses the devices.

shadcn/ui has no call controls. This is Joinery's own. It does no networking: you own the
stream and the call.

<Example @name="call-controls-demo" @title="Call Controls" />

## Installation

```bash
pnpm add @ember-joinery/ember
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add call-controls
```

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { CallControls } from '@ember-joinery/ember'
```

## Usage

```gts
import { CallControls } from '@ember-joinery/ember'

<template>
  <CallControls
    @stream={{this.stream}}
    @onDeviceChange={{this.useDevice}}
    @onLeave={{this.leave}}
  />
</template>
```

- Give `@stream` the stream that the user sends, from `getUserMedia`.
- The camera and microphone toggles set `track.enabled` on the tracks of `@stream`. A track that
  is off sends black frames or silence. The tracks do not stop.
- A toggle shows only when `@stream` has a track of that kind.
- The menus list the devices from `enumerateDevices`. They show the device of `@stream`.
- When the user chooses a device, `@onDeviceChange(kind, deviceId)` gets it. Open a new stream
  with that `deviceId`, stop the old one, and give the new one to `@stream`.
- "Leave" shows only with `@onLeave`. End the call there, and stop the stream.

The browser hides the labels of the devices until the user allows a camera or a microphone.
Until then, the menus show "Device 1", "Device 2" and so on.

## API Reference

### CallControls

| Argument          | Type                                               | Default | What it does                                              |
| ----------------- | -------------------------------------------------- | ------- | --------------------------------------------------------- |
| `@stream`         | `MediaStream \| null`                              |         | The stream whose tracks the toggles turn on and off       |
| `@onDeviceChange` | `(kind: CallDeviceKind, deviceId: string) => void` |         | Called with the device the user chooses                   |
| `@onLeave`        | `() => void`                                       |         | Called when the user presses "Leave"                      |
| `@name`           | `string`                                           |         | Its name, for `CallControlsHarness` (`data-test-jn-name`) |

`CallDeviceKind` is `'videoinput' | 'audioinput'`. Attributes go on the root `<div>`.

### Data attributes

| Attribute           | Value              |
| ------------------- | ------------------ |
| `class`             | `jn-call-controls` |
| `data-slot`         | `call-controls`    |
| `data-test-jn`      | `call-controls`    |
| `data-test-jn-name` | its `@name`        |

### Built-in strings

Each string is a message in `messages.ts`, with an id that starts with
`joinery.call-controls.`. Translate them as [Translation](/primitives/i18n.md) tells.

## Keyboard interactions

The buttons are a WAI-ARIA [toolbar](https://www.w3.org/WAI/ARIA/apg/patterns/toolbar/). The
menus come after it, because their arrow keys choose a device.

| Key                       | What it does                                    |
| ------------------------- | ----------------------------------------------- |
| `Tab`                     | Moves focus into the toolbar, then to each menu |
| `ArrowRight`, `ArrowLeft` | Moves to the next or the previous button        |
| `Home`, `End`             | Moves to the first or the last button           |
| `Enter`, `Space`          | Presses the button                              |

The arrow keys follow the text direction. In a menu, the keys are the native `<select>` keys.

## Accessibility

- The toolbar is named "Call controls".
- The camera and microphone buttons are toggle buttons with `aria-pressed`. Pressed means on.
- The menus are named "Choose a camera" and "Choose a microphone".

## Testing

Use `setupFakeCamera(hooks)` from `@ember-joinery/test-support` for the devices. Ask its
`getUserMedia` for `audio` to get an audio track too. `CallControlsHarness` drives the component:

```ts
import { CallControlsHarness, setupFakeCamera } from '@ember-joinery/test-support'

setupFakeCamera(hooks)

const call = new CallControlsHarness()
await call.toggleMicrophone()
assert.false(call.microphoneOn)
await call.chooseCamera('back')
```

| Member                                     | What it is                                        |
| ------------------------------------------ | ------------------------------------------------- |
| `toolbar`                                  | The `ToolbarHarness` of its buttons               |
| `controls`                                 | The name of each button, in order                 |
| `camera`, `microphone`                     | The `ToggleHarness` of each, or `null`            |
| `cameraOn`, `microphoneOn`                 | Whether each is on                                |
| `cameraMenu`, `microphoneMenu`             | The `NativeSelectHarness` of each menu, or `null` |
| `canLeave`                                 | Whether it has "Leave"                            |
| `toggleCamera()`, `toggleMicrophone()`     | Press a toggle                                    |
| `chooseCamera(id)`, `chooseMicrophone(id)` | Choose a device in a menu, by its `deviceId`      |
| `leave()`                                  | Press "Leave"                                     |

## Upstream

shadcn/ui has no call controls, so there is no upstream source and no parity map. The Camera
Controls PRD (`docs/prd/2026-12-08-camera-controls`) records this as decision DEC-1.
