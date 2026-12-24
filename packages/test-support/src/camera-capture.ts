import { click, settled, triggerEvent, waitUntil } from '@ember/test-helpers'
import { Harness } from './harness.ts'
import { SliderHarness } from './slider.ts'
import { ToolbarHarness } from './toolbar.ts'
import { accessibleName } from './-private/checkable.ts'

/**
 * Drives a `<CameraCapture>` from `@ember-joinery/ember`: its state, its controls (a toolbar),
 * the photo, and the file it offers when the camera is blocked or missing. Pair it with
 * `setupFakeCamera(hooks)`, which gives the browser a camera that a test controls.
 *
 *   const camera = new CameraCaptureHarness('avatar') // <CameraCapture @name="avatar">
 *   await camera.start()
 *   assert.strictEqual(camera.state, 'live')
 *   await camera.takePhoto()
 *   assert.true(camera.hasPhoto)
 */
export class CameraCaptureHarness extends Harness {
  static override component = 'camera-capture'

  /**
   * Its state: `idle`, `requesting`, `live`, `recording`, `captured`, `denied` or
   * `no-device`.
   */
  get state(): string | null {
    return this.element.getAttribute('data-state')
  }

  /** Its accessible name (the region's `aria-label`). */
  get label(): string {
    return accessibleName(this.element)
  }

  /** The toolbar of its controls. */
  get toolbar(): ToolbarHarness {
    return this.child(ToolbarHarness)
  }

  /** The accessible name of each control, in order. */
  get controls(): string[] {
    return this.toolbar.labels
  }

  /** A control by its part: `start`, `take-photo`, `retake`, `switch`, `torch`, `record`, `stop`, `close`, `try-again` or `choose-file`. */
  control(name: string): HTMLElement | null {
    return this.toolbar.queryPart(name)
  }

  /** Whether it shows that control. */
  hasControl(name: string): boolean {
    return this.control(name) !== null
  }

  /** The preview `<video>`, while the camera is open. */
  get video(): HTMLVideoElement | null {
    return this.queryPart<HTMLVideoElement>('video')
  }

  /** Whether the preview shows a stream. */
  get isPreviewing(): boolean {
    const video = this.video
    return !!video && !video.hidden && video.srcObject !== null
  }

  /** The photo `<img>`, in `captured`. */
  get photo(): HTMLImageElement | null {
    return this.queryPart<HTMLImageElement>('photo')
  }

  get hasPhoto(): boolean {
    return this.photo !== null
  }

  /** The message it shows when it is blocked or has no camera: title and description. */
  get message(): string {
    const alert = this.queryPart('denied') ?? this.queryPart('no-device')
    return alert?.textContent?.replace(/\s+/g, ' ').trim() ?? ''
  }

  /** Whether it shows the "Recording" status. */
  get isRecording(): boolean {
    return this.queryPart('recording') !== null
  }

  /** The zoom slider, when the camera can zoom. */
  get zoom(): SliderHarness | null {
    const slider = this.queryPart('zoom')
    return slider ? this.child(SliderHarness) : null
  }

  async #press(name: string): Promise<void> {
    const control = this.control(name)
    if (!control) throw new Error(`${this} has no "${name}" control (state ${this.state})`)
    await click(control)
  }

  /** Presses "Start camera" and waits for the camera to open, or to fail. */
  async start(): Promise<void> {
    await this.#press('start')
    await this.#waitForRequest()
  }

  /** Presses "Try again" and waits for the camera to open, or to fail. */
  async tryAgain(): Promise<void> {
    await this.#press('try-again')
    await this.#waitForRequest()
  }

  /** Presses "Take photo" and waits for the photo. */
  async takePhoto(): Promise<void> {
    await this.#press('take-photo')
    await waitUntil(() => this.state !== 'live', { timeout: 5000 })
    await settled()
  }

  /** Presses "Retake". */
  async retake(): Promise<void> {
    await this.#press('retake')
  }

  /** Presses "Switch camera" and waits for the other camera. */
  async switchCamera(): Promise<void> {
    await this.#press('switch')
    await this.#waitForRequest()
  }

  /** Presses the light's toggle. */
  async toggleTorch(): Promise<void> {
    await this.#press('torch')
  }

  /** Presses "Record". */
  async record(): Promise<void> {
    await this.#press('record')
  }

  /** Presses "Stop recording". The recording is reported once the recorder stops. */
  async stopRecording(): Promise<void> {
    await this.#press('stop')
  }

  /** Presses "Turn off camera". */
  async turnOff(): Promise<void> {
    await this.#press('close')
  }

  /** Chooses a file, as the file dialog that "Choose a file" opens does. */
  async chooseFile(file: File): Promise<void> {
    await triggerEvent(this.part('file'), 'change', { files: [file] })
  }

  async #waitForRequest(): Promise<void> {
    await waitUntil(() => this.state !== 'requesting', { timeout: 5000 })
    await settled()
  }
}
