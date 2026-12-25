import Component from '@glimmer/component'
import { hash } from '@ember/helper'
import { on } from '@ember/modifier'
import { action } from '@ember/object'
import type { TOC } from '@ember/component/template-only'
import type { WithBoundArgs } from '@glint/template'
import {
  ArrowDown,
  ArrowLeft,
  ArrowRight,
  ArrowUp,
  ChevronDown,
  ChevronLeft,
  ChevronRight,
  ChevronUp,
  RotateCcw,
  ZoomIn,
  ZoomOut,
} from 'lucide'
import { ControllableState } from '@ember-joinery/primitives/controllable-state'
import {
  clamp3D,
  DEFAULT_CAMERA_3D,
  DEFAULT_ORBIT_LIMITS,
  dolly3D,
  elementRef,
  gesture,
  gestureMachine,
  orbit3D,
  pan3D,
  type Camera3D,
  type DragInput,
  type GestureMachine,
  type OrbitLimits,
} from '@ember-joinery/primitives/gesture'
import { idFor } from '@ember-joinery/primitives/id'
import { t, translate } from '@ember-joinery/primitives/i18n'
import { visuallyHidden } from '@ember-joinery/primitives/visually-hidden'
import Button from './button.gts'
import RovingToolbar, { type ToolbarParts } from './toolbar.gts'
import Icon, { type IconNode } from './icon.gts'
import { messages } from '../messages.ts'

export type { Camera3D } from '@ember-joinery/primitives/gesture'

/** A named view that a toolbar button moves the camera to. */
export interface CameraPreset {
  /** Its id, for the harness (`data-test-jn-value`). */
  name: string
  /** The button's text. */
  label: string
  /** The camera's state there. What it leaves out stays as it is (often the target and distance). */
  state: Partial<Camera3D>
}

/** How far one arrow key or orbit button turns the camera, in degrees. */
const DEFAULT_ORBIT_STEP = 15

/** How much one zoom key or button moves the camera closer. */
const ZOOM_STEP = 1.25

/** How far one pan key or button moves the target, as a part of the distance. */
const PAN_STEP = 0.1

/** Degrees of orbit for each CSS pixel of drag. */
const DRAG_DEGREES = 0.4

const round = (value: number, places = 0): number => {
  const scale = 10 ** places
  return Math.round(value * scale) / scale
}

export interface CameraControlsSignature {
  Args: {
    /** The camera's state. Pass it to control the camera; leave it out to let it own it. */
    state?: Camera3D
    /** The starting state when uncontrolled, and the state that Reset goes back to. */
    defaultState?: Camera3D
    /** Called with each new state: a drag, a wheel, a key or a button. */
    onChange?: (state: Camera3D) => void
    /** The closest the camera goes to its target. Default 0.5. */
    minDistance?: number
    /** The farthest the camera goes from its target. Default 100. */
    maxDistance?: number
    /** The lowest elevation, in degrees. Default -90 (from below). */
    minElevation?: number
    /** The highest elevation, in degrees. Default 90 (from above). */
    maxElevation?: number
    /** The toolbar's views. Default Front, Top and Side. Pass `[]` for none. */
    presets?: CameraPreset[]
    /** How far one arrow key or orbit button turns the camera, in degrees. Default 15. */
    orbitStep?: number
    /** The view's accessible name, such as `Chair model`. */
    label?: string
    /** No gestures, keys or buttons while it is true. */
    disabled?: boolean
    /** Its name, for its harness (`data-test-jn-name`). */
    name?: string
  }
  Blocks: {
    default: [CameraControlsParts]
  }
  Element: HTMLDivElement
}

/** What camera controls yield. */
export interface CameraControlsParts {
  /** The view: the area that takes the gestures and the keys. Put the renderer in it. */
  View: WithBoundArgs<typeof View, 'controls'>
  /** The buttons: orbit, pan, zoom, the views and reset. */
  Toolbar: WithBoundArgs<typeof Toolbar, 'controls'>
  /** The current state, for a renderer. */
  state: Camera3D
  /** The state as text, as a screen reader reads it. */
  description: string
  /** Turns the camera by `dAzimuth` and raises it by `dElevation` degrees. */
  orbit: (dAzimuth: number, dElevation: number) => void
  /** Moves the target along the camera's right and up axes, in scene units. */
  pan: (right: number, up: number) => void
  zoomIn: () => void
  zoomOut: () => void
  reset: () => void
  /** Moves the camera to a preset, by its `name`. */
  goTo: (name: string) => void
  /** Asks for a new state. */
  setState: (state: Camera3D) => void
}

/**
 * Controls for a 3D camera that orbits a target: drag to turn, a right drag or Shift to pan,
 * the wheel or a pinch to zoom, keys, and toolbar buttons for each action (WCAG 2.2 SC 2.5.7).
 * It renders nothing in 3D: it yields a `Camera3D` state for a renderer, such as the `Scene` of
 * `@ember-joinery/scene`, to apply.
 *
 *   <CameraControls @label="Chair" as |cc|>
 *     <cc.View><Scene @scene={{this.scene}} @state={{cc.state}} /></cc.View>
 *     <cc.Toolbar />
 *   </CameraControls>
 *
 * Joinery's own: shadcn/ui has no camera controls.
 */
export default class CameraControls extends Component<CameraControlsSignature> {
  camera = new ControllableState<Camera3D>({
    name: 'state',
    value: () => this.args.state,
    defaultValue: () => this.args.defaultState,
    onChange: () => this.args.onChange,
    fallback: DEFAULT_CAMERA_3D,
  })

  gestures: GestureMachine = gestureMachine(this, {
    drag: (dx: number, dy: number, input: DragInput) => this.dragBy(dx, dy, input),
    zoom: (factor: number) => this.dolly(1 / factor),
  })

  viewport: HTMLElement | null = null

  get limits(): OrbitLimits {
    return {
      minDistance: this.args.minDistance ?? DEFAULT_ORBIT_LIMITS.minDistance,
      maxDistance: this.args.maxDistance ?? DEFAULT_ORBIT_LIMITS.maxDistance,
      minElevation: this.args.minElevation ?? DEFAULT_ORBIT_LIMITS.minElevation,
      maxElevation: this.args.maxElevation ?? DEFAULT_ORBIT_LIMITS.maxElevation,
    }
  }

  get state(): Camera3D {
    return clamp3D(this.camera.value, this.limits)
  }

  get orbitStep(): number {
    return this.args.orbitStep ?? DEFAULT_ORBIT_STEP
  }

  get presets(): CameraPreset[] {
    return (
      this.args.presets ?? [
        {
          name: 'front',
          label: translate(this, messages.cameraControlsPresetFront),
          state: { azimuth: 0, elevation: 0 },
        },
        {
          name: 'top',
          label: translate(this, messages.cameraControlsPresetTop),
          state: { azimuth: 0, elevation: 90 },
        },
        {
          name: 'side',
          label: translate(this, messages.cameraControlsPresetSide),
          state: { azimuth: 90, elevation: 0 },
        },
      ]
    )
  }

  get description(): string {
    const { azimuth, elevation, distance } = this.state
    return translate(this, messages.cameraControlsState, {
      azimuth: round(azimuth),
      elevation: round(elevation),
      distance: round(distance, 2),
    })
  }

  get roleDescription(): string {
    return translate(this, messages.cameraControlsRoleDescription)
  }

  /** @internal The root's id: the toolbar's parts name it as their owner, for the harness. */
  get rootId(): string {
    return idFor(this, 'root')
  }

  get descriptionId(): string {
    return idFor(this, 'instructions')
  }

  get stateId(): string {
    return idFor(this, 'state')
  }

  get canZoomIn(): boolean {
    return this.state.distance > this.limits.minDistance
  }

  get canZoomOut(): boolean {
    return this.state.distance < this.limits.maxDistance
  }

  get canOrbitUp(): boolean {
    return this.state.elevation < this.limits.maxElevation
  }

  get canOrbitDown(): boolean {
    return this.state.elevation > this.limits.minElevation
  }

  setState = (state: Camera3D): void => {
    if (this.args.disabled) return
    this.camera.set(clamp3D(state, this.limits))
  }

  orbit = (dAzimuth: number, dElevation: number): void => {
    this.setState(orbit3D(this.state, dAzimuth, dElevation, this.limits))
  }

  pan = (right: number, up: number): void => {
    this.setState(pan3D(this.state, right, up))
  }

  dolly(factor: number): void {
    this.setState(dolly3D(this.state, factor, this.limits))
  }

  /**
   * A drag: the scene follows the pointer. Turning, a drag to the right turns the camera to
   * the left around the target; panning, it moves the target so the scene moves right.
   */
  dragBy(dx: number, dy: number, input: DragInput): void {
    if (input.pan) {
      const height = this.viewport?.clientHeight || 1
      // One view height of drag moves the target about one distance.
      const scale = this.state.distance / height
      this.pan(-dx * scale, dy * scale)
    } else {
      this.orbit(-dx * DRAG_DEGREES, dy * DRAG_DEGREES)
    }
  }

  zoomIn = (): void => this.dolly(1 / ZOOM_STEP)
  zoomOut = (): void => this.dolly(ZOOM_STEP)

  reset = (): void => {
    this.setState(this.args.defaultState ?? DEFAULT_CAMERA_3D)
  }

  goTo = (name: string): void => {
    const preset = this.presets.find(p => p.name === name)
    if (preset) this.setState({ ...this.state, ...preset.state })
  }

  orbitLeft = (): void => this.orbit(-this.orbitStep, 0)
  orbitRight = (): void => this.orbit(this.orbitStep, 0)
  orbitUp = (): void => this.orbit(0, this.orbitStep)
  orbitDown = (): void => this.orbit(0, -this.orbitStep)

  #panStep(): number {
    return this.state.distance * PAN_STEP
  }

  panLeft = (): void => this.pan(-this.#panStep(), 0)
  panRight = (): void => this.pan(this.#panStep(), 0)
  panUp = (): void => this.pan(0, this.#panStep())
  panDown = (): void => this.pan(0, -this.#panStep())

  registerViewport = (element: HTMLElement | null): void => {
    this.viewport = element
  }

  /**
   * The view's keys: the arrows turn the camera the way they point (Shift and an arrow pans),
   * plus and minus zoom, and 0 or Home resets.
   */
  @action
  keydown(event: KeyboardEvent): void {
    if (this.args.disabled || event.altKey || event.ctrlKey || event.metaKey) return
    if (this.#key(event.key, event.shiftKey)) event.preventDefault()
  }

  /** Turns or pans the camera for an arrow key. Whether `key` is one. */
  #arrow(key: string, shift: boolean): boolean {
    const arrows = new Map<string, [orbit: () => void, pan: () => void]>([
      ['ArrowLeft', [this.orbitLeft, this.panLeft]],
      ['ArrowRight', [this.orbitRight, this.panRight]],
      ['ArrowUp', [this.orbitUp, this.panUp]],
      ['ArrowDown', [this.orbitDown, this.panDown]],
    ])
    const arrow = arrows.get(key)
    if (!arrow) return false
    arrow[shift ? 1 : 0]()
    return true
  }

  #key(key: string, shift: boolean): boolean {
    if (this.#arrow(key, shift)) return true
    switch (key) {
      case '+':
      case '=':
        this.zoomIn()
        return true
      case '-':
      case '_':
        this.zoomOut()
        return true
      case '0':
      case 'Home':
        this.reset()
        return true
      default:
        return false
    }
  }

  <template>
    <div
      class="jn-camera-controls"
      data-slot="camera-controls"
      id={{this.rootId}}
      data-test-jn="camera-controls"
      data-test-jn-name={{@name}}
      data-disabled={{if @disabled ""}}
      ...attributes
    >
      {{yield
        (hash
          View=(component View controls=this)
          Toolbar=(component Toolbar controls=this)
          state=this.state
          description=this.description
          orbit=this.orbit
          pan=this.pan
          zoomIn=this.zoomIn
          zoomOut=this.zoomOut
          reset=this.reset
          goTo=this.goTo
          setState=this.setState
        )
      }}
    </div>
  </template>
}

const join = (a: string, b: string): string => `${a} ${b}`
const vector = (v: readonly number[]): string => v.join(',')

interface ViewSignature {
  Args: {
    /** @internal Bound by the controls. */
    controls: CameraControls
  }
  Blocks: { default: [] }
  Element: HTMLDivElement
}

/**
 * The area that takes the gestures and the keys. Its block is the renderer. It carries the
 * state as `data-jn-*` attributes, and as text that a screen reader reads after each change.
 */
const View: TOC<ViewSignature> = <template>
  <div
    class="jn-camera-controls-view"
    data-slot="camera-controls-view"
    data-test-jn-part="view"
    data-jn-azimuth={{@controls.state.azimuth}}
    data-jn-elevation={{@controls.state.elevation}}
    data-jn-distance={{@controls.state.distance}}
    data-jn-target={{vector @controls.state.target}}
    role="group"
    aria-roledescription={{@controls.roleDescription}}
    aria-label={{@controls.args.label}}
    aria-describedby={{join @controls.descriptionId @controls.stateId}}
    tabindex={{if @controls.args.disabled "-1" "0"}}
    {{elementRef @controls.registerViewport}}
    {{gesture @controls.gestures disabled=@controls.args.disabled preventContextMenu=true}}
    {{on "keydown" @controls.keydown}}
    ...attributes
  >
    {{yield}}
    <span id={{@controls.descriptionId}} {{visuallyHidden}}>{{t
        messages.cameraControlsInstructions
      }}</span>
    <output
      id={{@controls.stateId}}
      data-test-jn-part="state"
      aria-live="polite"
      {{visuallyHidden}}
    >{{@controls.description}}</output>
  </div>
</template>

interface ToolButtonSignature {
  Args: {
    /** The toolbar's roving-focus modifier. */
    item: ToolbarParts['item']
    /** The component's root id, so the harness finds the button inside the toolbar. */
    owner: string
    icon: IconNode
    label: string
    action: () => void
    part: string
    /** The whole component is disabled: the button is `disabled`. */
    disabled?: boolean
    /**
     * The button can't act now (a limit is reached): it is `aria-disabled`, so it keeps focus
     * and its place in the toolbar's arrow-key order.
     */
    unavailable?: boolean
  }
  Element: HTMLButtonElement | HTMLAnchorElement
}

const unlessUnavailable = (unavailable: boolean | undefined, action: () => void) => () => {
  if (!unavailable) action()
}

const ToolButton: TOC<ToolButtonSignature> = <template>
  <Button
    {{@item}}
    @variant="outline"
    @size="icon-sm"
    type="button"
    disabled={{@disabled}}
    aria-disabled={{if @unavailable "true"}}
    data-test-jn-part={{@part}}
    data-test-jn-owner={{@owner}}
    {{on "click" (unlessUnavailable @unavailable @action)}}
    ...attributes
  >
    <Icon @icon={{@icon}} />
    <span {{visuallyHidden}}>{{@label}}</span>
  </Button>
</template>

const not = (value: boolean): boolean => !value

const goTo = (controls: CameraControls, name: string) => () => controls.goTo(name)

interface ToolbarSignature {
  Args: {
    /** @internal Bound by the controls. */
    controls: CameraControls
  }
  Blocks: { default: [ToolbarParts] }
  Element: HTMLDivElement
}

interface ButtonsSignature {
  Args: {
    controls: CameraControls
    /** The toolbar's roving-focus modifier. */
    item: ToolbarParts['item']
  }
}

/** Turns the camera in four directions. */
const OrbitButtons: TOC<ButtonsSignature> = <template>
  <ToolButton
    @item={{@item}}
    @owner={{@controls.rootId}}
    @icon={{ArrowLeft}}
    @label={{t messages.cameraControlsOrbitLeft}}
    @action={{@controls.orbitLeft}}
    @part="orbit-left"
    @disabled={{@controls.args.disabled}}
  />
  <ToolButton
    @item={{@item}}
    @owner={{@controls.rootId}}
    @icon={{ArrowUp}}
    @label={{t messages.cameraControlsOrbitUp}}
    @action={{@controls.orbitUp}}
    @part="orbit-up"
    @disabled={{@controls.args.disabled}}
    @unavailable={{not @controls.canOrbitUp}}
  />
  <ToolButton
    @item={{@item}}
    @owner={{@controls.rootId}}
    @icon={{ArrowDown}}
    @label={{t messages.cameraControlsOrbitDown}}
    @action={{@controls.orbitDown}}
    @part="orbit-down"
    @disabled={{@controls.args.disabled}}
    @unavailable={{not @controls.canOrbitDown}}
  />
  <ToolButton
    @item={{@item}}
    @owner={{@controls.rootId}}
    @icon={{ArrowRight}}
    @label={{t messages.cameraControlsOrbitRight}}
    @action={{@controls.orbitRight}}
    @part="orbit-right"
    @disabled={{@controls.args.disabled}}
  />
</template>

/** Pans the camera in four directions. */
const PanButtons: TOC<ButtonsSignature> = <template>
  <ToolButton
    @item={{@item}}
    @owner={{@controls.rootId}}
    @icon={{ChevronLeft}}
    @label={{t messages.cameraControlsPanLeft}}
    @action={{@controls.panLeft}}
    @part="pan-left"
    @disabled={{@controls.args.disabled}}
  />
  <ToolButton
    @item={{@item}}
    @owner={{@controls.rootId}}
    @icon={{ChevronUp}}
    @label={{t messages.cameraControlsPanUp}}
    @action={{@controls.panUp}}
    @part="pan-up"
    @disabled={{@controls.args.disabled}}
  />
  <ToolButton
    @item={{@item}}
    @owner={{@controls.rootId}}
    @icon={{ChevronDown}}
    @label={{t messages.cameraControlsPanDown}}
    @action={{@controls.panDown}}
    @part="pan-down"
    @disabled={{@controls.args.disabled}}
  />
  <ToolButton
    @item={{@item}}
    @owner={{@controls.rootId}}
    @icon={{ChevronRight}}
    @label={{t messages.cameraControlsPanRight}}
    @action={{@controls.panRight}}
    @part="pan-right"
    @disabled={{@controls.args.disabled}}
  />
</template>

/** Zooms the camera out and in. */
const ZoomButtons: TOC<ButtonsSignature> = <template>
  <ToolButton
    @item={{@item}}
    @owner={{@controls.rootId}}
    @icon={{ZoomOut}}
    @label={{t messages.cameraControlsZoomOut}}
    @action={{@controls.zoomOut}}
    @part="zoom-out"
    @disabled={{@controls.args.disabled}}
    @unavailable={{not @controls.canZoomOut}}
  />
  <ToolButton
    @item={{@item}}
    @owner={{@controls.rootId}}
    @icon={{ZoomIn}}
    @label={{t messages.cameraControlsZoomIn}}
    @action={{@controls.zoomIn}}
    @part="zoom-in"
    @disabled={{@controls.args.disabled}}
    @unavailable={{not @controls.canZoomIn}}
  />
</template>

/** The views, where there are any. */
const PresetButtons: TOC<ButtonsSignature> = <template>
  {{#if @controls.presets.length}}
    <span class="jn-camera-controls-separator" aria-hidden="true"></span>
    <div
      class="jn-camera-controls-presets"
      data-slot="camera-controls-presets"
      role="group"
      aria-label={{t messages.cameraControlsPresets}}
    >
      {{#each @controls.presets as |preset|}}
        <Button
          @variant="outline"
          @size="sm"
          type="button"
          {{@item}}
          disabled={{@controls.args.disabled}}
          data-test-jn-part="preset"
          data-test-jn-owner={{@controls.rootId}}
          data-test-jn-value={{preset.name}}
          {{on "click" (goTo @controls preset.name)}}
        >{{preset.label}}</Button>
      {{/each}}
    </div>
  {{/if}}
</template>

/**
 * The camera's buttons: turn in four directions, pan in four directions, zoom, the views and
 * reset. Its own block goes after them, for more buttons.
 */
const Toolbar: TOC<ToolbarSignature> = <template>
  <RovingToolbar
    class="jn-camera-controls-toolbar"
    data-slot="camera-controls-toolbar"
    data-test-jn-part="toolbar"
    aria-label={{t messages.cameraControlsToolbarLabel}}
    ...attributes
    as |bar|
  >
    <OrbitButtons @controls={{@controls}} @item={{bar.item}} />
    <span class="jn-camera-controls-separator" aria-hidden="true"></span>
    <PanButtons @controls={{@controls}} @item={{bar.item}} />
    <span class="jn-camera-controls-separator" aria-hidden="true"></span>
    <ZoomButtons @controls={{@controls}} @item={{bar.item}} />
    <PresetButtons @controls={{@controls}} @item={{bar.item}} />
    <ToolButton
      @item={{bar.item}}
      @owner={{@controls.rootId}}
      @icon={{RotateCcw}}
      @label={{t messages.cameraControlsReset}}
      @action={{@controls.reset}}
      @part="reset"
      @disabled={{@controls.args.disabled}}
    />
    {{yield bar}}
  </RovingToolbar>
</template>
