import { isObject } from '@sindresorhus/is'
import type { TestHooks } from './test-hooks.ts'

/** A camera that `setupFakeCamera` lists. */
export interface FakeCameraDevice {
  deviceId: string
  label: string
  /** Default `videoinput`. */
  kind?: MediaDeviceKind
}

/** What the fake camera does when `getUserMedia` is called. */
export type FakeCameraFailure = 'NotAllowedError' | 'NotFoundError' | 'OverconstrainedError'

export interface FakeCameraOptions {
  /**
   * The cameras and microphones it lists. Default one camera, `Fake camera`, and one
   * microphone, `Fake microphone`.
   */
  devices?: FakeCameraDevice[]
  /** Makes `getUserMedia` reject with this `DOMException`. */
  fail?: FakeCameraFailure
  /** What `track.getCapabilities()` reports beyond the canvas's own: `{ zoom: {…}, torch: true }`. */
  capabilities?: Record<string, unknown>
  /** The frame's size. Default 320 by 240. */
  width?: number
  height?: number
}

/** What a test reads, and changes, about the fake camera. */
export interface FakeCamera {
  /** The constraints of each `getUserMedia` call, in order. */
  readonly requests: MediaStreamConstraints[]
  /** The streams it gave, in order. */
  readonly streams: MediaStream[]
  /** The constraints each `applyConstraints` call asked for, in order. */
  readonly applied: MediaTrackConstraints[]
  /** The next calls reject with this, or, with `undefined`, succeed. */
  fail: FakeCameraFailure | undefined
  /** The devices it lists. */
  devices: FakeCameraDevice[]
  /** Whether every track of every stream it gave has stopped. */
  readonly allStopped: boolean
}

/**
 * Gives the browser a camera that the test controls, for each test of the module:
 * `navigator.mediaDevices.getUserMedia` returns a real stream (a canvas's `captureStream()`,
 * so `<video>`, photos and `MediaRecorder` work in headless Chrome; with `audio`, it adds a
 * tone from an `AudioContext`), and `enumerateDevices` lists the devices you give. It restores the browser's own after each test.
 *
 *   const camera = setupFakeCamera(hooks, { devices: [front, back] })
 *   camera.fail = 'NotAllowedError' // the next request is blocked
 */
export function setupFakeCamera(hooks: TestHooks, options: FakeCameraOptions = {}): FakeCamera {
  const state = {
    requests: [] as MediaStreamConstraints[],
    streams: [] as MediaStream[],
    applied: [] as MediaTrackConstraints[],
    fail: undefined as FakeCameraFailure | undefined,
    devices: [] as FakeCameraDevice[],
    get allStopped(): boolean {
      return this.streams.every(stream =>
        stream.getTracks().every(track => track.readyState === 'ended'),
      )
    },
  }
  let original: PropertyDescriptor | undefined
  let timer: ReturnType<typeof setInterval> | undefined
  let audioContexts: AudioContext[] = []

  hooks.beforeEach(() => {
    state.requests.length = 0
    state.streams.length = 0
    state.applied.length = 0
    state.fail = options.fail
    state.devices = [
      ...(options.devices ?? [
        { deviceId: 'fake-camera', label: 'Fake camera' },
        { deviceId: 'fake-microphone', label: 'Fake microphone', kind: 'audioinput' as const },
      ]),
    ]
    original = Object.getOwnPropertyDescriptor(navigator, 'mediaDevices')

    const width = options.width ?? 320
    const height = options.height ?? 240
    let frame = 0
    const canvases: HTMLCanvasElement[] = []
    audioContexts = []
    timer = setInterval(() => {
      frame++
      for (const canvas of canvases) paint(canvas, frame)
    }, 50)

    const devicesOf = (kind: MediaDeviceKind) =>
      state.devices.filter(device => (device.kind ?? 'videoinput') === kind)

    const fake = {
      async getUserMedia(constraints: MediaStreamConstraints = {}): Promise<MediaStream> {
        state.requests.push(constraints)
        if (state.fail) throw new DOMException('Fake camera failure.', state.fail)
        const cameras = devicesOf('videoinput')
        const microphones = devicesOf('audioinput')
        if (constraints.video && cameras.length === 0) {
          throw new DOMException('No camera.', 'NotFoundError')
        }
        if (constraints.audio && microphones.length === 0) {
          throw new DOMException('No microphone.', 'NotFoundError')
        }
        const device = pick(cameras, constraints.video)
        const canvas = document.createElement('canvas')
        canvas.width = width
        canvas.height = height
        paint(canvas, frame)
        canvases.push(canvas)
        const stream = canvas.captureStream(30)
        const track = stream.getVideoTracks()[0]!
        const own = track.getCapabilities?.bind(track)
        const settings = track.getSettings.bind(track)
        const extra = options.capabilities ?? {}
        Object.assign(track, {
          getCapabilities: () => ({ ...(own?.() ?? {}), ...extra, deviceId: device?.deviceId }),
          getSettings: () => ({ ...settings(), deviceId: device?.deviceId }),
          applyConstraints: async (applied: MediaTrackConstraints) => {
            state.applied.push(applied)
          },
        })
        // The stream comes from the canvas: with no video asked for, its track goes.
        if (!constraints.video) stream.removeTrack(track)
        if (constraints.audio) {
          const microphone = pick(microphones, constraints.audio)!
          const audio = new AudioContext()
          audioContexts.push(audio)
          const destination = audio.createMediaStreamDestination()
          const tone = audio.createOscillator()
          tone.connect(destination)
          tone.start()
          const sound = destination.stream.getAudioTracks()[0]!
          const soundSettings = sound.getSettings.bind(sound)
          Object.assign(sound, {
            getSettings: () => ({ ...soundSettings(), deviceId: microphone.deviceId }),
          })
          stream.addTrack(sound)
        }
        state.streams.push(stream)
        return stream
      },
      async enumerateDevices(): Promise<MediaDeviceInfo[]> {
        return state.devices.map(
          ({ deviceId, label, kind = 'videoinput' }) =>
            ({ deviceId, label, kind, groupId: 'fake', toJSON: () => ({}) }) as MediaDeviceInfo,
        )
      },
      addEventListener() {},
      removeEventListener() {},
    }
    Object.defineProperty(navigator, 'mediaDevices', { configurable: true, value: fake })
  })

  hooks.afterEach(() => {
    if (timer) clearInterval(timer)
    for (const audio of audioContexts) void audio.close()
    for (const stream of state.streams) for (const track of stream.getTracks()) track.stop()
    if (original) Object.defineProperty(navigator, 'mediaDevices', original)
    else delete (navigator as { mediaDevices?: MediaDevices }).mediaDevices
  })

  return state
}

/** The device that a constraint asks for (`{ deviceId: { exact } }`), or the first one. */
function pick(
  devices: FakeCameraDevice[],
  constraint: boolean | MediaTrackConstraints | undefined,
): FakeCameraDevice | undefined {
  const wanted =
    isObject(constraint) && constraint.deviceId
      ? String((constraint.deviceId as ConstrainDOMStringParameters).exact ?? constraint.deviceId)
      : undefined
  return devices.find(device => device.deviceId === wanted) ?? devices[0]
}

/** Draws a frame that changes, so the stream has new frames to send. */
function paint(canvas: HTMLCanvasElement, frame: number): void {
  const context = canvas.getContext('2d')!
  context.fillStyle = `hsl(${(frame * 12) % 360} 60% 50%)`
  context.fillRect(0, 0, canvas.width, canvas.height)
  context.fillStyle = '#fff'
  context.fillRect((frame * 4) % canvas.width, canvas.height / 2 - 10, 20, 20)
}
