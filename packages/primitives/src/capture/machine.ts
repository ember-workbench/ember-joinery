// Importing @switchyard-ts/ember wires tracking and test waiters: `settled()` waits for the
// camera to open.
import '@switchyard-ts/ember'
import { isNumber, isString, isUndefined } from '@sindresorhus/is'
import { tracked } from '@glimmer/tracking'
import { registerDestructor } from '@ember/destroyable'
import { buildWaiter } from '@ember/test-waiters'
import { always, invoke, Machine, onEntry, State, transition } from '@switchyard-ts/core'
import { machine } from '@switchyard-ts/ember'

/** Which camera to ask for: the one that faces the user, or the one on the back. */
export type FacingMode = 'user' | 'environment'

/** Why the camera did not open: the user or the browser blocked it, or there is none to open. */
export type CaptureFailure = 'denied' | 'no-device'

/** A zoom range that the camera reports, in its own units (often 1 to 10). */
export interface ZoomRange {
  min: number
  max: number
  step: number
}

/** What the camera can do beyond a preview, from `track.getCapabilities()`. */
export interface CaptureCapabilities {
  /** The zoom range, or `undefined` when the camera cannot zoom. */
  zoom: ZoomRange | undefined
  /** Whether the camera has a light that it can turn on. */
  torch: boolean
}

export class CaptureState extends State {
  declare private readonly brand: never
  /** No stream: nothing has asked for the camera yet, or it was closed. */
  static Idle = CaptureState.of('idle')
  /** `getUserMedia` is waiting: the browser shows its permission prompt. */
  static Requesting = CaptureState.of('requesting')
  /** The preview runs. */
  static Live = CaptureState.of('live')
  /** A `MediaRecorder` records the stream. */
  static Recording = CaptureState.of('recording')
  /** A photo is taken. The stream still runs, for a retake. */
  static Captured = CaptureState.of('captured')
  /** The user or the browser blocked the camera. */
  static Denied = CaptureState.of('denied')
  /** There is no camera, or none that fits, or the browser has no camera API. */
  static NoDevice = CaptureState.of('no-device')
}

/** What a capture reports to, and where it finds the camera. */
export interface CaptureHost {
  /** The browser's camera API: `navigator.mediaDevices`, or `undefined` where there is none. */
  mediaDevices(): MediaDevices | undefined
  /** Whether to ask for the microphone too, for a recording with sound. Default `false`. */
  audio?(): boolean
  /** A recording stopped, and this is its video. */
  recorded?(video: Blob): void
}

/** `settled()` waits from the recorder's stop until its video is reported. */
const recorderWaiter = buildWaiter('@ember-joinery/primitives:capture-recording')

/** The error names that mean "blocked", as `getUserMedia` rejects with them. */
const DENIED = new Set(['NotAllowedError', 'SecurityError', 'PermissionDeniedError'])

/** Sorts a `getUserMedia` rejection: blocked, or no camera that fits. */
export function failureOf(error: unknown): CaptureFailure {
  const name = (error as { name?: unknown } | null)?.name
  return isString(name) && DENIED.has(name) ? 'denied' : 'no-device'
}

/** What a video track says it can do, where the browser has `getCapabilities`. */
export function capabilitiesOf(track: MediaStreamTrack | undefined): CaptureCapabilities {
  const capabilities = (track?.getCapabilities?.() ?? {}) as Record<string, unknown>
  const zoom = capabilities['zoom'] as Partial<ZoomRange> | undefined
  return {
    zoom:
      zoom && isNumber(zoom.min) && isNumber(zoom.max) && zoom.max > zoom.min
        ? { min: zoom.min, max: zoom.max, step: zoom.step ?? 0.1 }
        : undefined,
    torch: capabilities['torch'] === true,
  }
}

/** Whether this browser can record a stream. */
export function canRecord(): boolean {
  return !isUndefined((globalThis as { MediaRecorder?: unknown }).MediaRecorder)
}

/**
 * The life cycle of a device camera, as a chart: it opens only when the user asks, then runs a
 * preview, records, or holds a photo, or it is blocked or has no camera. Leaving a state stops
 * what it started, and `stop()` closes the camera.
 *
 *   const capture = captureMachine(this, { mediaDevices: () => navigator.mediaDevices })
 *   capture.open()          // Idle → Requesting → Live (or Denied, or NoDevice)
 *   capture.captured(blob)  // Live → Captured
 */
export class CaptureMachine extends Machine<CaptureState> {
  readonly host: CaptureHost

  /** The camera's stream, while it is open. */
  @tracked stream: MediaStream | null = null
  /** Every camera the browser lists. Their labels are empty until the user allows one. */
  @tracked devices: MediaDeviceInfo[] = []
  /** The camera to open: a `deviceId`, which beats `facingMode`. */
  @tracked deviceId: string | undefined = undefined
  /** The way the camera faces, when no `deviceId` is chosen. */
  @tracked facingMode: FacingMode = 'user'
  /** What the open camera can do. */
  @tracked capabilities: CaptureCapabilities = { zoom: undefined, torch: false }
  /** The zoom now, while the camera can zoom. */
  @tracked zoom: number | undefined = undefined
  /** Whether the light is on. */
  @tracked torch = false
  /** The photo, in `Captured`. */
  @tracked photo: Blob | null = null
  /** Why it failed last, in `Denied` or `NoDevice`. */
  failure: CaptureFailure | undefined = undefined

  constructor(host: CaptureHost) {
    super()
    this.host = host
  }

  /** The video track of the open stream. */
  get track(): MediaStreamTrack | undefined {
    return this.stream?.getVideoTracks()[0]
  }

  /** The cameras, without microphones and speakers. */
  get cameras(): MediaDeviceInfo[] {
    return this.devices.filter(device => device.kind === 'videoinput')
  }

  get isNoDevice(): boolean {
    return this.failure === 'no-device'
  }

  // ----- Opening -----------------------------------------------------------------------------

  /** The user asked for the camera, or to try again. */
  @transition({
    from: [CaptureState.Idle, CaptureState.Denied, CaptureState.NoDevice],
    to: CaptureState.Requesting,
  })
  open() {}

  @invoke(CaptureState.Requesting, { onDone: CaptureState.Live, onError: CaptureState.Denied })
  async request(signal: AbortSignal): Promise<void> {
    this.close()
    const devices = this.host.mediaDevices()
    try {
      if (!devices?.getUserMedia) {
        throw new DOMException('This browser has no camera API.', 'NotSupportedError')
      }
      const video: MediaTrackConstraints = this.deviceId
        ? { deviceId: { exact: this.deviceId } }
        : { facingMode: this.facingMode }
      const stream = await devices.getUserMedia({ video, audio: this.host.audio?.() ?? false })
      if (signal.aborted) {
        stopTracks(stream)
        return
      }
      this.stream = stream
      this.capabilities = capabilitiesOf(this.track)
      this.zoom = this.#zoomNow()
      this.torch = false
      this.failure = undefined
      // After the stream, so the labels are there.
      this.devices = (await devices.enumerateDevices?.()) ?? []
    } catch (error) {
      this.failure = failureOf(error)
      throw error
    }
  }

  /** The zoom of the camera as it opens, or its least, where it can zoom. */
  #zoomNow(): number | undefined {
    const settings = (this.track?.getSettings?.() ?? {}) as Record<string, unknown>
    if (this.capabilities.zoom === undefined) return undefined
    return isNumber(settings['zoom']) ? settings['zoom'] : this.capabilities.zoom.min
  }

  /** `Denied` was entered for a camera that is not there: it is `NoDevice`. */
  @always({ from: CaptureState.Denied, to: CaptureState.NoDevice, guard: 'isNoDevice' })
  noDevice() {}

  /** Another camera: the one with this `deviceId`, or the next one, or the other way round. */
  @transition({ from: [CaptureState.Live, CaptureState.Captured], to: CaptureState.Requesting })
  switchCamera(deviceId?: string) {
    if (deviceId) {
      this.deviceId = deviceId
      return
    }
    const cameras = this.cameras
    if (cameras.length > 1) {
      const current = this.track?.getSettings?.().deviceId ?? this.deviceId
      const index = cameras.findIndex(camera => camera.deviceId === current)
      this.deviceId = cameras[(index + 1) % cameras.length]!.deviceId
    } else {
      this.deviceId = undefined
      this.facingMode = this.facingMode === 'user' ? 'environment' : 'user'
    }
  }

  /** The user closed the camera. */
  @transition({
    from: [
      CaptureState.Requesting,
      CaptureState.Live,
      CaptureState.Recording,
      CaptureState.Captured,
    ],
    to: CaptureState.Idle,
  })
  closeCamera() {}

  @onEntry(CaptureState.Idle)
  closed() {
    this.close()
  }

  @onEntry(CaptureState.Denied)
  blocked() {
    this.close()
  }

  // ----- Photos --------------------------------------------------------------------------------

  /** A photo was taken from the preview. */
  @transition({ from: CaptureState.Live, to: CaptureState.Captured })
  captured(photo: Blob) {
    this.photo = photo
  }

  /** Back to the preview, for another photo. */
  @transition({ from: CaptureState.Captured, to: CaptureState.Live })
  retake() {
    this.photo = null
  }

  // ----- Recording -----------------------------------------------------------------------------

  @transition({ from: CaptureState.Live, to: CaptureState.Recording, guard: () => canRecord() })
  record() {}

  @transition({ from: CaptureState.Recording, to: CaptureState.Live })
  stopRecording() {}

  /** Records while in `Recording`. Leaving the state stops the recorder, which then reports. */
  @invoke(CaptureState.Recording)
  recording(): () => void {
    const stream = this.stream
    if (!stream) return () => {}
    const recorder = new MediaRecorder(stream)
    const chunks: Blob[] = []
    recorder.addEventListener('dataavailable', event => {
      if (event.data.size > 0) chunks.push(event.data)
    })
    let token: unknown
    recorder.addEventListener('stop', () => {
      try {
        this.host.recorded?.(new Blob(chunks, { type: recorder.mimeType || 'video/webm' }))
      } finally {
        if (token) recorderWaiter.endAsync(token)
      }
    })
    recorder.start()
    return () => {
      if (recorder.state === 'inactive') return
      token = recorderWaiter.beginAsync()
      recorder.stop()
    }
  }

  // ----- Zoom and light ------------------------------------------------------------------------

  /** Zooms the camera, within its range. It does nothing on a camera that cannot zoom. */
  async setZoom(zoom: number): Promise<void> {
    const range = this.capabilities.zoom
    const track = this.track
    if (!range || !track) return
    const value = Math.min(range.max, Math.max(range.min, zoom))
    this.zoom = value
    await track.applyConstraints({ advanced: [{ zoom: value } as MediaTrackConstraintSet] })
  }

  /** Turns the light on or off. It does nothing on a camera with no light. */
  async setTorch(on: boolean): Promise<void> {
    const track = this.track
    if (!this.capabilities.torch || !track) return
    this.torch = on
    await track.applyConstraints({ advanced: [{ torch: on } as MediaTrackConstraintSet] })
  }

  /** Stops the stream's tracks, and forgets it. */
  close(): void {
    if (this.stream) stopTracks(this.stream)
    this.stream = null
    this.photo = null
    this.capabilities = { zoom: undefined, torch: false }
    this.zoom = undefined
    this.torch = false
  }
}

function stopTracks(stream: MediaStream): void {
  for (const track of stream.getTracks()) track.stop()
}

/** A started `CaptureMachine`, stopped (and its camera closed) when `owner` is destroyed. */
export function captureMachine(owner: object, host: CaptureHost): CaptureMachine {
  const capture = machine(owner, new CaptureMachine(host))
  registerDestructor(owner, () => capture.close())
  return capture
}
