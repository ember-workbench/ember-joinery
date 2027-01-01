import { isUndefined } from '@sindresorhus/is'
import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { registerDestructor } from '@ember/destroyable'
import type { TOC } from '@ember/component/template-only'
import type Owner from '@ember/owner'
import {
  Camera,
  CameraOff,
  Circle,
  Square,
  FlashlightOff,
  Flashlight,
  RefreshCw,
  SwitchCamera,
} from 'lucide'
import {
  canRecord,
  captureMachine,
  CaptureState,
  photoOf,
  srcObject,
  type CaptureMachine,
  type FacingMode,
} from '@ember-joinery/primitives/capture'
import { t, translate } from '@ember-joinery/primitives/i18n'
import { shellCapture } from '@ember-joinery/primitives/shell'
import Alert from './alert.gts'
import Button from './button.gts'
import Icon from './icon.gts'
import Slider from './slider.gts'
import Spinner from './spinner.gts'
import Toggle from './toggle.gts'
import Toolbar from './toolbar.gts'
import { messages } from '../messages.ts'

export interface CameraCaptureSignature {
  Args: {
    /** The camera to open first: `user` (the front one, the default) or `environment`. */
    facingMode?: FacingMode
    /** Called with each photo the user takes: the preview's frame, as a JPEG `Blob`. */
    onCapture?: (photo: Blob) => void
    /**
     * Called with each recording when it stops: a video `Blob` from `MediaRecorder`. The
     * "Record" button shows only where the browser has `MediaRecorder`.
     */
    onRecord?: (video: Blob) => void
    /** Whether to ask for the microphone too, so that a recording has sound. Default `false`. */
    audio?: boolean
    /**
     * Called with the file the user chooses when the camera is blocked or missing. Without it,
     * the component offers no file.
     */
    onFile?: (file: File) => void
    /** Which files "Choose a file" takes, as `<input type="file">`'s `accept`. Default `image/*`. */
    accept?: string
    /** Its name, for `CameraCaptureHarness` (`data-test-jn-name`). */
    name?: string
  }
  Element: HTMLDivElement
}

/**
 * A device camera: a preview, a photo or a recording, another camera, and zoom and a light where the camera
 * has them. Joinery's own (shadcn/ui has no camera). It asks for the camera only when the user
 * presses "Start camera", and stops the camera when it is turned off or removed. When the
 * camera is blocked or missing, it tells the user what to do and offers a file instead.
 *
 *   <CameraCapture @facingMode="environment" @onCapture={{this.save}} @onFile={{this.save}} />
 *   <CameraCapture @audio={{true}} @onRecord={{this.upload}} />
 *
 * The controls are a WAI-ARIA toolbar: one tab stop, and the arrow keys move between them.
 */
export default class CameraCapture extends Component<CameraCaptureSignature> {
  readonly capture: CaptureMachine

  /** An object URL for the photo, while one is shown. */
  @tracked photoUrl: string | undefined = undefined

  constructor(owner: Owner, args: CameraCaptureSignature['Args']) {
    super(owner, args)
    this.capture = captureMachine(this, {
      mediaDevices: () => (isUndefined(globalThis.navigator) ? undefined : navigator.mediaDevices),
      audio: () => this.args.audio ?? false,
      recorded: video => this.args.onRecord?.(video),
    })
    this.capture.facingMode = args.facingMode ?? 'user'
    registerDestructor(this, () => this.forgetPhoto())
  }

  /** The camera is on. */
  get isCapturing(): boolean {
    return this.capture.stream !== null
  }

  get state(): string {
    return this.capture.state.value
  }

  get isIdle(): boolean {
    return this.capture.state === CaptureState.Idle
  }

  get isRequesting(): boolean {
    return this.capture.state === CaptureState.Requesting
  }

  /** The preview runs: live, or recording. */
  get isLive(): boolean {
    return this.capture.state === CaptureState.Live || this.capture.state === CaptureState.Recording
  }

  get isRecording(): boolean {
    return this.capture.state === CaptureState.Recording
  }

  /** Whether this browser can record: it has `MediaRecorder`. */
  get canRecord(): boolean {
    return canRecord()
  }

  get isCaptured(): boolean {
    return this.capture.state === CaptureState.Captured
  }

  get isDenied(): boolean {
    return this.capture.state === CaptureState.Denied
  }

  get isNoDevice(): boolean {
    return this.capture.state === CaptureState.NoDevice
  }

  get isFailed(): boolean {
    return this.isDenied || this.isNoDevice
  }

  get canSwitch(): boolean {
    return this.capture.cameras.length > 1
  }

  get zoomValue(): number[] {
    return [this.capture.zoom ?? this.capture.capabilities.zoom?.min ?? 0]
  }

  get accept(): string {
    return this.args.accept ?? 'image/*'
  }

  zoomLabel = (): string => translate(this, messages.cameraCaptureZoom)

  start = (): void => {
    this.capture.facingMode = this.args.facingMode ?? this.capture.facingMode
    this.capture.open()
  }

  turnOff = (): void => {
    this.forgetPhoto()
    this.capture.closeCamera()
  }

  switchCamera = (): void => {
    this.capture.switchCamera()
  }

  takePhoto = async (event: Event): Promise<void> => {
    const root = (event.currentTarget as HTMLElement).closest('.jn-camera-capture')
    const video = root?.querySelector('video')
    if (!video || this.capture.state !== CaptureState.Live) return
    const photo = await photoOf(video)
    if (this.capture.state !== CaptureState.Live) return
    this.forgetPhoto()
    this.photoUrl = URL.createObjectURL(photo)
    this.capture.captured(photo)
    this.args.onCapture?.(photo)
  }

  record = (): void => {
    this.capture.record()
  }

  stopRecording = (): void => {
    this.capture.stopRecording()
  }

  retake = (): void => {
    this.forgetPhoto()
    this.capture.retake()
  }

  setZoom = (value: number[]): void => {
    void this.capture.setZoom(value[0]!)
  }

  setTorch = (on: boolean): void => {
    void this.capture.setTorch(on)
  }

  chooseFile = (event: Event): void => {
    const root = (event.currentTarget as HTMLElement).closest('.jn-camera-capture')
    root?.querySelector<HTMLInputElement>('input[type="file"]')?.click()
  }

  choseFile = (event: Event): void => {
    const input = event.currentTarget as HTMLInputElement
    const file = input.files?.[0]
    if (file) this.args.onFile?.(file)
    input.value = ''
  }

  forgetPhoto(): void {
    if (this.photoUrl) URL.revokeObjectURL(this.photoUrl)
    this.photoUrl = undefined
  }

  <template>
    <div
      class="jn-camera-capture"
      role="region"
      aria-label={{t messages.cameraCaptureLabel}}
      data-slot="camera-capture"
      data-state={{this.state}}
      data-test-jn="camera-capture"
      data-test-jn-name={{@name}}
      ...attributes
      {{! In an app shell, the controls leave room for the larger island while the camera is on. }}
      {{shellCapture this.isCapturing}}
    >
      <div class="jn-camera-capture-view" data-slot="camera-capture-view">
        {{#if this.capture.stream}}
          <video
            class="jn-camera-capture-video"
            data-slot="camera-capture-video"
            data-test-jn-part="video"
            aria-label={{t messages.cameraCapturePreview}}
            hidden={{this.isCaptured}}
            autoplay
            muted
            playsinline
            {{srcObject this.capture.stream}}
          ></video>
        {{/if}}
        {{#if this.isRecording}}
          <p
            class="jn-camera-capture-status"
            role="status"
            data-slot="camera-capture-status"
            data-test-jn-part="recording"
          ><Icon @icon={{Circle}} class="fill-current" />{{t messages.cameraCaptureRecording}}</p>
        {{/if}}
        <CameraMessage @camera={{this}} />
      </div>

      <Toolbar
        class="jn-camera-capture-controls"
        aria-label={{t messages.cameraCaptureControls}}
        data-test-jn-part="controls"
        as |bar|
      >
        <StateControls @camera={{this}} @item={{bar.item}} />
        {{#if this.capture.stream}}
          <Button
            {{bar.item}}
            @variant="ghost"
            data-test-jn-part="close"
            {{on "click" this.turnOff}}
          >{{t messages.cameraCaptureClose}}</Button>
        {{/if}}
      </Toolbar>

      <ZoomSlider @camera={{this}} />

      {{#if @onFile}}
        {{! eslint-disable-next-line ember/template-require-input-label -- The input is hidden. A button opens it. }}
        <input
          type="file"
          accept={{this.accept}}
          hidden
          tabindex="-1"
          aria-hidden="true"
          data-test-jn-part="file"
          {{on "change" this.choseFile}}
        />
      {{/if}}
    </div>
  </template>
}

interface PartSignature {
  Args: { camera: CameraCapture }
}

interface ControlsSignature {
  Args: {
    camera: CameraCapture
    /** The toolbar's roving-focus modifier. */
    item: Toolbar['roving']['item']
  }
}

/** Why there is no preview: the camera is blocked, or there is none. */
const FailureAlert: TOC<PartSignature> = <template>
  <Alert
    class="jn-camera-capture-alert"
    @variant={{if @camera.isDenied "destructive"}}
    data-test-jn-part={{if @camera.isDenied "denied" "no-device"}}
    as |a|
  >
    <Icon @icon={{CameraOff}} />
    {{#if @camera.isDenied}}
      <a.Title>{{t messages.cameraCaptureDeniedTitle}}</a.Title>
      <a.Description>{{t messages.cameraCaptureDeniedDescription}}</a.Description>
    {{else}}
      <a.Title>{{t messages.cameraCaptureNoDeviceTitle}}</a.Title>
      <a.Description>{{t messages.cameraCaptureNoDeviceDescription}}</a.Description>
    {{/if}}
  </Alert>
</template>

/** The photo, or what the camera waits for. */
const CameraMessage: TOC<PartSignature> = <template>
  {{#if @camera.isCaptured}}
    <img
      class="jn-camera-capture-photo"
      data-slot="camera-capture-photo"
      data-test-jn-part="photo"
      src={{@camera.photoUrl}}
      alt={{t messages.cameraCapturePhoto}}
    />
  {{else if @camera.isIdle}}
    <p class="jn-camera-capture-message" data-test-jn-part="idle">
      <Icon @icon={{CameraOff}} />
      {{t messages.cameraCaptureIdle}}
    </p>
  {{else if @camera.isRequesting}}
    <p class="jn-camera-capture-message" data-test-jn-part="requesting">
      <Spinner @label={{t messages.cameraCaptureRequesting}} />
      <span aria-hidden="true">{{t messages.cameraCaptureRequesting}}</span>
    </p>
  {{else if @camera.isFailed}}
    <FailureAlert @camera={{@camera}} />
  {{/if}}
</template>

/** The controls while the preview runs: a photo, a recording, another camera and the light. */
const LiveControls: TOC<ControlsSignature> = <template>
  <Button {{@item}} data-test-jn-part="take-photo" {{on "click" @camera.takePhoto}}>
    <Icon @icon={{Camera}} data-icon="inline-start" />
    {{t messages.cameraCaptureTakePhoto}}
  </Button>
  {{#if @camera.canRecord}}
    <Button {{@item}} @variant="outline" data-test-jn-part="record" {{on "click" @camera.record}}>
      <Icon @icon={{Circle}} data-icon="inline-start" />
      {{t messages.cameraCaptureRecord}}
    </Button>
  {{/if}}
  {{#if @camera.canSwitch}}
    <Button
      {{@item}}
      @variant="outline"
      @size="icon"
      aria-label={{t messages.cameraCaptureSwitch}}
      data-test-jn-part="switch"
      {{on "click" @camera.switchCamera}}
    ><Icon @icon={{SwitchCamera}} /></Button>
  {{/if}}
  {{#if @camera.capture.capabilities.torch}}
    <Toggle
      {{@item}}
      @variant="outline"
      @pressed={{@camera.capture.torch}}
      @onPressedChange={{@camera.setTorch}}
      aria-label={{t messages.cameraCaptureTorch}}
      data-test-jn-part="torch"
      as |pressed|
    >
      {{#if pressed}}<Icon @icon={{Flashlight}} />{{else}}<Icon @icon={{FlashlightOff}} />{{/if}}
    </Toggle>
  {{/if}}
</template>

/** The controls after a failure: try again, or choose a file. */
const FailureControls: TOC<ControlsSignature> = <template>
  <Button {{@item}} data-test-jn-part="try-again" {{on "click" @camera.start}}>
    {{t messages.cameraCaptureTryAgain}}
  </Button>
  {{#if @camera.args.onFile}}
    <Button
      {{@item}}
      @variant="outline"
      data-test-jn-part="choose-file"
      {{on "click" @camera.chooseFile}}
    >{{t messages.cameraCaptureChooseFile}}</Button>
  {{/if}}
</template>

/** The controls that the state of the camera calls for. */
const StateControls: TOC<ControlsSignature> = <template>
  {{#if @camera.isIdle}}
    <Button {{@item}} data-test-jn-part="start" {{on "click" @camera.start}}>
      <Icon @icon={{Camera}} data-icon="inline-start" />
      {{t messages.cameraCaptureStart}}
    </Button>
  {{else if @camera.isRecording}}
    <Button
      {{@item}}
      @variant="destructive"
      data-test-jn-part="stop"
      {{on "click" @camera.stopRecording}}
    >
      <Icon @icon={{Square}} data-icon="inline-start" />
      {{t messages.cameraCaptureStopRecording}}
    </Button>
  {{else if @camera.isLive}}
    <LiveControls @camera={{@camera}} @item={{@item}} />
  {{else if @camera.isCaptured}}
    <Button {{@item}} data-test-jn-part="retake" {{on "click" @camera.retake}}>
      <Icon @icon={{RefreshCw}} data-icon="inline-start" />
      {{t messages.cameraCaptureRetake}}
    </Button>
  {{else if @camera.isFailed}}
    <FailureControls @camera={{@camera}} @item={{@item}} />
  {{/if}}
</template>

/** The zoom, while the preview runs and the camera can zoom. */
const ZoomSlider: TOC<PartSignature> = <template>
  {{#if @camera.isLive}}
    {{#if @camera.capture.capabilities.zoom}}
      <div class="jn-camera-capture-zoom" data-slot="camera-capture-zoom">
        <Slider
          @value={{@camera.zoomValue}}
          @onValueChange={{@camera.setZoom}}
          @min={{@camera.capture.capabilities.zoom.min}}
          @max={{@camera.capture.capabilities.zoom.max}}
          @step={{@camera.capture.capabilities.zoom.step}}
          @getThumbLabel={{@camera.zoomLabel}}
          data-test-jn-part="zoom"
        />
      </div>
    {{/if}}
  {{/if}}
</template>
