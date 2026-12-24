import { isUndefined } from '@sindresorhus/is'
import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { registerDestructor } from '@ember/destroyable'
import type Owner from '@ember/owner'
import { Mic, MicOff, PhoneOff, Video, VideoOff } from 'lucide'
import { listDevices } from '@ember-joinery/primitives/capture'
import { afterRenderOf } from '@ember-joinery/primitives/image-edit'
import { t, translate } from '@ember-joinery/primitives/i18n'
import Button from './button.gts'
import Icon from './icon.gts'
import NativeSelect from './native-select.gts'
import Toggle from './toggle.gts'
import Toolbar from './toolbar.gts'
import { messages } from '../messages.ts'

/** The kinds of device a call uses: a camera or a microphone. */
export type CallDeviceKind = 'videoinput' | 'audioinput'

/** A device as the menus show it: its id, and its label or a stand-in. */
export interface CallDevice {
  deviceId: string
  label: string
}

export interface CallControlsSignature {
  Args: {
    /** The call's own stream: the camera and microphone the user sends. */
    stream: MediaStream | null | undefined
    /**
     * Called when the user chooses another camera or microphone. Open a stream with that
     * `deviceId` and pass it back as `@stream`.
     */
    onDeviceChange?: (kind: CallDeviceKind, deviceId: string) => void
    /** Called when the user presses "Leave". Without it, there is no "Leave" button. */
    onLeave?: () => void
    /** Its name, for `CallControlsHarness` (`data-test-jn-name`). */
    name?: string
  }
  Element: HTMLDivElement
}

const mediaDevices = (): MediaDevices | undefined =>
  isUndefined(globalThis.navigator) ? undefined : navigator.mediaDevices

/**
 * The controls of a video call: the camera and the microphone on or off, a menu of each kind of
 * device, and "Leave". Joinery's own (shadcn/ui has none). It does no networking: it turns the
 * tracks of `@stream` on and off (`track.enabled`), and leaves new streams and the call to you.
 *
 *   <CallControls
 *     @stream={{this.stream}}
 *     @onDeviceChange={{this.useDevice}}
 *     @onLeave={{this.leave}}
 *   />
 *
 * The buttons are a WAI-ARIA toolbar: one tab stop, and the arrow keys move between them. The
 * device menus are native selects after it, since their arrow keys choose a device.
 */
export default class CallControls extends Component<CallControlsSignature> {
  @tracked devices: MediaDeviceInfo[] = []
  /** Changes when a track is turned on or off, which nothing else tracks. */
  @tracked private version = 0

  constructor(owner: Owner, args: CallControlsSignature['Args']) {
    super(owner, args)
    const devices = mediaDevices()
    if (devices?.addEventListener) {
      const changed = () => void this.loadDevices()
      devices.addEventListener('devicechange', changed)
      registerDestructor(this, () => devices.removeEventListener('devicechange', changed))
    }
  }

  /**
   * Lists the devices, and lists them again for each new stream: the browser hides their ids and
   * labels until the user allows a device.
   */
  refreshDevices = (): void => void this.loadDevices()

  async loadDevices(): Promise<void> {
    const devices = await listDevices(mediaDevices())
    if (!this.isDestroying) this.devices = devices
  }

  tracksOf(kind: CallDeviceKind): MediaStreamTrack[] {
    const stream = this.args.stream
    if (!stream) return []
    return kind === 'videoinput' ? stream.getVideoTracks() : stream.getAudioTracks()
  }

  isOn(kind: CallDeviceKind): boolean {
    void this.version
    return this.tracksOf(kind).some(track => track.enabled)
  }

  get hasCamera(): boolean {
    return this.tracksOf('videoinput').length > 0
  }

  get hasMicrophone(): boolean {
    return this.tracksOf('audioinput').length > 0
  }

  get cameraOn(): boolean {
    return this.isOn('videoinput')
  }

  get microphoneOn(): boolean {
    return this.isOn('audioinput')
  }

  menuOf(kind: CallDeviceKind): CallDevice[] {
    return this.devices
      .filter(device => device.kind === kind)
      .map((device, index) => ({
        deviceId: device.deviceId,
        label: device.label || translate(this, messages.callControlsDevice, { index: index + 1 }),
      }))
  }

  get cameras(): CallDevice[] {
    return this.menuOf('videoinput')
  }

  get microphones(): CallDevice[] {
    return this.menuOf('audioinput')
  }

  /** The `deviceId` of the track of that kind in `@stream`, as its settings report it. */
  currentOf(kind: CallDeviceKind): string | undefined {
    return this.tracksOf(kind)[0]?.getSettings?.().deviceId
  }

  get currentCamera(): string | undefined {
    return this.currentOf('videoinput')
  }

  get currentMicrophone(): string | undefined {
    return this.currentOf('audioinput')
  }

  setOn = (kind: CallDeviceKind, on: boolean): void => {
    for (const track of this.tracksOf(kind)) track.enabled = on
    this.version++
  }

  choose = (kind: CallDeviceKind, deviceId: string): void => {
    this.args.onDeviceChange?.(kind, deviceId)
  }

  leave = (): void => {
    this.args.onLeave?.()
  }

  <template>
    <div
      class="jn-call-controls"
      data-slot="call-controls"
      data-test-jn="call-controls"
      data-test-jn-name={{@name}}
      ...attributes
      {{afterRenderOf this.refreshDevices @stream}}
    >
      <Toolbar
        class="jn-call-controls-bar"
        aria-label={{t messages.callControlsLabel}}
        data-test-jn-part="controls"
        as |bar|
      >
        {{#if this.hasCamera}}
          <Toggle
            {{bar.item}}
            @variant="outline"
            @pressed={{this.cameraOn}}
            @onPressedChange={{fn this.setOn "videoinput"}}
            aria-label={{t messages.callControlsCamera}}
            data-test-jn-part="camera"
            as |pressed|
          >
            {{#if pressed}}<Icon @icon={{Video}} />{{else}}<Icon @icon={{VideoOff}} />{{/if}}
          </Toggle>
        {{/if}}
        {{#if this.hasMicrophone}}
          <Toggle
            {{bar.item}}
            @variant="outline"
            @pressed={{this.microphoneOn}}
            @onPressedChange={{fn this.setOn "audioinput"}}
            aria-label={{t messages.callControlsMicrophone}}
            data-test-jn-part="microphone"
            as |pressed|
          >
            {{#if pressed}}<Icon @icon={{Mic}} />{{else}}<Icon @icon={{MicOff}} />{{/if}}
          </Toggle>
        {{/if}}
        {{#if @onLeave}}
          <Button
            {{bar.item}}
            @variant="destructive"
            data-test-jn-part="leave"
            {{on "click" this.leave}}
          >
            <Icon @icon={{PhoneOff}} data-icon="inline-start" />
            {{t messages.callControlsLeave}}
          </Button>
        {{/if}}
      </Toolbar>

      <div class="jn-call-controls-devices" data-slot="call-controls-devices">
        {{#if this.cameras.length}}
          <NativeSelect
            @size="sm"
            @name="camera"
            @value={{this.currentCamera}}
            @onValueChange={{fn this.choose "videoinput"}}
            aria-label={{t messages.callControlsChooseCamera}}
            as |s|
          >
            {{#each this.cameras as |device|}}
              <s.Option @value={{device.deviceId}}>{{device.label}}</s.Option>
            {{/each}}
          </NativeSelect>
        {{/if}}
        {{#if this.microphones.length}}
          <NativeSelect
            @size="sm"
            @name="microphone"
            @value={{this.currentMicrophone}}
            @onValueChange={{fn this.choose "audioinput"}}
            aria-label={{t messages.callControlsChooseMicrophone}}
            as |s|
          >
            {{#each this.microphones as |device|}}
              <s.Option @value={{device.deviceId}}>{{device.label}}</s.Option>
            {{/each}}
          </NativeSelect>
        {{/if}}
      </div>
    </div>
  </template>
}
