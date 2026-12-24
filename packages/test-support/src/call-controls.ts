import { Harness } from './harness.ts'
import { NativeSelectHarness } from './native-select.ts'
import { ToggleHarness } from './toggle.ts'
import { ToolbarHarness } from './toolbar.ts'
import { click } from '@ember/test-helpers'

/**
 * Drives a `<CallControls>` from `@ember-joinery/ember`: the camera and microphone toggles,
 * "Leave", and the device menus. Pair it with `setupFakeCamera(hooks)` for the devices.
 *
 *   const call = new CallControlsHarness('call') // <CallControls @name="call">
 *   await call.toggleMicrophone()
 *   assert.false(call.microphoneOn)
 *   await call.chooseCamera('back')
 */
export class CallControlsHarness extends Harness {
  static override component = 'call-controls'

  /** The toolbar of its buttons. */
  get toolbar(): ToolbarHarness {
    return this.child(ToolbarHarness)
  }

  /** The accessible name of each button, in order. */
  get controls(): string[] {
    return this.toolbar.labels
  }

  /** The camera toggle, or `null` when the stream has no video. */
  get camera(): ToggleHarness | null {
    return this.#toggle('camera')
  }

  /** The microphone toggle, or `null` when the stream has no audio. */
  get microphone(): ToggleHarness | null {
    return this.#toggle('microphone')
  }

  /** Whether the camera is on (its toggle is pressed). */
  get cameraOn(): boolean {
    return this.camera?.isPressed ?? false
  }

  /** Whether the microphone is on (its toggle is pressed). */
  get microphoneOn(): boolean {
    return this.microphone?.isPressed ?? false
  }

  /** The camera menu, or `null` when the browser lists no camera. */
  get cameraMenu(): NativeSelectHarness | null {
    return this.#menu('camera')
  }

  /** The microphone menu, or `null` when the browser lists no microphone. */
  get microphoneMenu(): NativeSelectHarness | null {
    return this.#menu('microphone')
  }

  /** Whether it has a "Leave" button. */
  get canLeave(): boolean {
    return this.toolbar.queryPart('leave') !== null
  }

  async toggleCamera(): Promise<void> {
    await this.#required(this.camera, 'camera').toggle()
  }

  async toggleMicrophone(): Promise<void> {
    await this.#required(this.microphone, 'microphone').toggle()
  }

  /** Chooses a camera in the menu, by its `deviceId`. */
  async chooseCamera(deviceId: string): Promise<void> {
    await this.#required(this.cameraMenu, 'camera menu').select(deviceId)
  }

  /** Chooses a microphone in the menu, by its `deviceId`. */
  async chooseMicrophone(deviceId: string): Promise<void> {
    await this.#required(this.microphoneMenu, 'microphone menu').select(deviceId)
  }

  /** Presses "Leave". */
  async leave(): Promise<void> {
    await click(this.toolbar.part('leave'))
  }

  #toggle(part: string): ToggleHarness | null {
    const element = this.toolbar.queryPart(part)
    if (!element) return null
    const index = this.toolbar.findAll(ToggleHarness).findIndex(t => t.element === element)
    return this.toolbar.child(ToggleHarness, { index })
  }

  #menu(name: string): NativeSelectHarness | null {
    const menu = this.find(NativeSelectHarness, name)
    return menu.exists ? menu : null
  }

  #required<T>(value: T | null, what: string): T {
    if (value === null) throw new Error(`${this} has no ${what}`)
    return value
  }
}
