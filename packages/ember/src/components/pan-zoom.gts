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
  Maximize,
  RotateCcw,
  ZoomIn,
  ZoomOut,
} from 'lucide'
import { ControllableState } from '@ember-joinery/primitives/controllable-state'
import {
  DEFAULT_CAMERA_2D,
  elementRef,
  transform2D,
  fit2D,
  gesture,
  gestureMachine,
  pan2D,
  zoom2D,
  clamp2D,
  type Camera2D,
  type DragInput,
  type GestureMachine,
  type ZoomLimits,
} from '@ember-joinery/primitives/gesture'
import { idFor } from '@ember-joinery/primitives/id'
import { t, translate } from '@ember-joinery/primitives/i18n'
import { visuallyHidden } from '@ember-joinery/primitives/visually-hidden'
import Button from './button.gts'
import RovingToolbar, { type ToolbarParts } from './toolbar.gts'
import Icon, { type IconNode } from './icon.gts'
import { messages } from '../messages.ts'

export type { Camera2D } from '@ember-joinery/primitives/gesture'

/** How far an arrow key or a pan button moves the view, in CSS pixels. */
const DEFAULT_STEP = 40

/** How much a zoom key or button zooms. */
const ZOOM_STEP = 1.25

export interface PanZoomSignature {
  Args: {
    /** The view's state. Pass it to control the view; leave it out to let the view own it. */
    state?: Camera2D
    /** The starting state when uncontrolled, and the state that Reset goes back to. */
    defaultState?: Camera2D
    /** Called with each new state: a drag, a wheel, a key or a button. */
    onChange?: (state: Camera2D) => void
    /** The smallest zoom. Default 0.25. */
    minZoom?: number
    /** The largest zoom. Default 8. */
    maxZoom?: number
    /** How far an arrow key or pan button moves the view, in CSS pixels. Default 40. */
    step?: number
    /** The view's accessible name, such as `Floor plan`. */
    label?: string
    /** No gestures, keys or buttons while it is true. */
    disabled?: boolean
    /** Its name, for its harness (`data-test-jn-name`). */
    name?: string
  }
  Blocks: {
    default: [PanZoomParts]
  }
  Element: HTMLDivElement
}

/** What a pan and zoom view yields. */
export interface PanZoomParts {
  /** The view: the area that takes the gestures and the keys, with the content that moves. */
  Content: WithBoundArgs<typeof Content, 'view'>
  /** The buttons: zoom, pan, fit and reset, and the zoom level. */
  Toolbar: WithBoundArgs<typeof Toolbar, 'view'>
  /** The current state. */
  state: Camera2D
  zoomIn: () => void
  zoomOut: () => void
  /** Moves the view by (`dx`, `dy`) CSS pixels: positive `dx` shows more of the right. */
  pan: (dx: number, dy: number) => void
  fit: () => void
  reset: () => void
  /** Asks for a new state. */
  setState: (state: Camera2D) => void
}

/**
 * A view that pans and zooms its content: a floor plan, a map, a large image. Drag, the wheel
 * and a two-finger pinch move it, and so do the keys and the toolbar's buttons, so a user who
 * cannot drag can do each action with single clicks (WCAG 2.2 SC 2.5.7).
 *
 *   <PanZoom @label="Floor plan" as |pz|>
 *     <pz.Content><img src="/plan.svg" alt="Floor plan" /></pz.Content>
 *     <pz.Toolbar />
 *   </PanZoom>
 *
 * Joinery's own: shadcn/ui has no pan and zoom view.
 */
export default class PanZoom extends Component<PanZoomSignature> {
  camera = new ControllableState<Camera2D>({
    name: 'state',
    value: () => this.args.state,
    defaultValue: () => this.args.defaultState,
    onChange: () => this.args.onChange,
    fallback: DEFAULT_CAMERA_2D,
  })

  gestures: GestureMachine = gestureMachine(this, {
    drag: (dx: number, dy: number, _input: DragInput) => this.pan(-dx, -dy, true),
    zoom: (factor: number, clientX: number, clientY: number) =>
      this.zoomAtClient(factor, clientX, clientY),
  })

  viewport: HTMLElement | null = null
  content: HTMLElement | null = null

  get limits(): ZoomLimits {
    return { minZoom: this.args.minZoom ?? 0.25, maxZoom: this.args.maxZoom ?? 8 }
  }

  get state(): Camera2D {
    return clamp2D(this.camera.value, this.limits)
  }

  get percent(): number {
    return Math.round(this.state.zoom * 100)
  }

  get canZoomIn(): boolean {
    return this.state.zoom < this.limits.maxZoom
  }

  get canZoomOut(): boolean {
    return this.state.zoom > this.limits.minZoom
  }

  get step(): number {
    return this.args.step ?? DEFAULT_STEP
  }

  /** @internal The root's id: the toolbar's parts name it as their owner, for the harness. */
  get rootId(): string {
    return idFor(this, 'root')
  }

  get descriptionId(): string {
    return idFor(this, 'instructions')
  }

  get viewLabel(): string | undefined {
    return this.args.label
  }

  get roleDescription(): string {
    return translate(this, messages.panZoomRoleDescription)
  }

  setState = (state: Camera2D): void => {
    if (this.args.disabled) return
    this.camera.set(clamp2D(state, this.limits))
  }

  /**
   * Moves the view by (`dx`, `dy`): positive `dx` shows more of the right side. A drag passes
   * the pointer's own movement, so the content follows the pointer.
   */
  pan = (dx: number, dy: number, fromDrag = false): void => {
    void fromDrag
    this.setState(pan2D(this.state, -dx, -dy))
  }

  #center(): [number, number] {
    const view = this.viewport
    return view ? [view.clientWidth / 2, view.clientHeight / 2] : [0, 0]
  }

  zoomBy = (factor: number): void => {
    const [x, y] = this.#center()
    this.setState(zoom2D(this.state, factor, x, y, this.limits))
  }

  zoomAtClient(factor: number, clientX: number, clientY: number): void {
    const rect = this.viewport?.getBoundingClientRect()
    if (!rect) return
    this.setState(zoom2D(this.state, factor, clientX - rect.left, clientY - rect.top, this.limits))
  }

  zoomIn = (): void => this.zoomBy(ZOOM_STEP)

  zoomOut = (): void => this.zoomBy(1 / ZOOM_STEP)

  fit = (): void => {
    const view = this.viewport
    const content = this.content
    if (!view || !content) return
    this.setState(
      fit2D(
        content.offsetWidth,
        content.offsetHeight,
        view.clientWidth,
        view.clientHeight,
        this.limits,
      ),
    )
  }

  reset = (): void => {
    this.setState(this.args.defaultState ?? DEFAULT_CAMERA_2D)
  }

  panLeft = (): void => this.pan(-this.step, 0)
  panRight = (): void => this.pan(this.step, 0)
  panUp = (): void => this.pan(0, -this.step)
  panDown = (): void => this.pan(0, this.step)

  registerViewport = (element: HTMLElement | null): void => {
    this.viewport = element
  }

  registerContent = (element: HTMLElement | null): void => {
    this.content = element
  }

  /**
   * The view's keys: the arrows move the view the way they point (in both reading
   * directions), plus and minus zoom around the centre, and 0 resets.
   */
  @action
  keydown(event: KeyboardEvent): void {
    if (this.args.disabled || event.altKey || event.ctrlKey || event.metaKey) return
    const handled = this.#key(event.key)
    if (handled) event.preventDefault()
  }

  #key(key: string): boolean {
    switch (key) {
      case 'ArrowLeft':
        this.panLeft()
        return true
      case 'ArrowRight':
        this.panRight()
        return true
      case 'ArrowUp':
        this.panUp()
        return true
      case 'ArrowDown':
        this.panDown()
        return true
      case '+':
      case '=':
        this.zoomIn()
        return true
      case '-':
      case '_':
        this.zoomOut()
        return true
      case '0':
        this.reset()
        return true
      default:
        return false
    }
  }

  <template>
    <div
      class="jn-pan-zoom"
      data-slot="pan-zoom"
      id={{this.rootId}}
      data-test-jn="pan-zoom"
      data-test-jn-name={{@name}}
      data-disabled={{if @disabled ""}}
      ...attributes
    >
      {{yield
        (hash
          Content=(component Content view=this)
          Toolbar=(component Toolbar view=this)
          state=this.state
          zoomIn=this.zoomIn
          zoomOut=this.zoomOut
          pan=this.pan
          fit=this.fit
          reset=this.reset
          setState=this.setState
        )
      }}
    </div>
  </template>
}

interface ContentSignature {
  Args: {
    /** @internal Bound by the view. */
    view: PanZoom
  }
  Blocks: { default: [] }
  Element: HTMLDivElement
}

/** The area that takes the gestures and keys, and the content in it that moves. */
const Content: TOC<ContentSignature> = <template>
  <div
    class="jn-pan-zoom-viewport"
    data-slot="pan-zoom-viewport"
    data-test-jn-part="viewport"
    role="group"
    aria-roledescription={{@view.roleDescription}}
    aria-label={{@view.viewLabel}}
    aria-describedby={{@view.descriptionId}}
    tabindex={{if @view.args.disabled "-1" "0"}}
    {{elementRef @view.registerViewport}}
    {{gesture @view.gestures disabled=@view.args.disabled}}
    {{on "keydown" @view.keydown}}
    ...attributes
  >
    <div
      class="jn-pan-zoom-content"
      data-slot="pan-zoom-content"
      data-test-jn-part="content"
      {{elementRef @view.registerContent}}
      {{transform2D @view.state}}
    >{{yield}}</div>
    <span id={{@view.descriptionId}} {{visuallyHidden}}>{{t messages.panZoomInstructions}}</span>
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

interface ToolbarSignature {
  Args: {
    /** @internal Bound by the view. */
    view: PanZoom
  }
  Blocks: { default: [ToolbarParts] }
  Element: HTMLDivElement
}

const not = (value: boolean): boolean => !value

/**
 * The view's buttons: zoom out, the zoom level, zoom in, pan in four directions, fit and
 * reset. Its own block goes after them, for more buttons.
 */
const Toolbar: TOC<ToolbarSignature> = <template>
  <RovingToolbar
    class="jn-pan-zoom-toolbar"
    data-slot="pan-zoom-toolbar"
    data-test-jn-part="toolbar"
    aria-label={{t messages.panZoomToolbarLabel}}
    ...attributes
    as |bar|
  >
    <ToolButton
      @item={{bar.item}}
      @owner={{@view.rootId}}
      @icon={{ZoomOut}}
      @label={{t messages.panZoomZoomOut}}
      @action={{@view.zoomOut}}
      @part="zoom-out"
      @disabled={{@view.args.disabled}}
      @unavailable={{not @view.canZoomOut}}
    />
    <output
      class="jn-pan-zoom-level"
      data-slot="pan-zoom-level"
      data-test-jn-part="zoom-level"
      data-test-jn-owner={{@view.rootId}}
      aria-live="polite"
    >{{t messages.panZoomZoomLevel (hash percent=@view.percent)}}</output>
    <ToolButton
      @item={{bar.item}}
      @owner={{@view.rootId}}
      @icon={{ZoomIn}}
      @label={{t messages.panZoomZoomIn}}
      @action={{@view.zoomIn}}
      @part="zoom-in"
      @disabled={{@view.args.disabled}}
      @unavailable={{not @view.canZoomIn}}
    />
    <ToolButton
      @item={{bar.item}}
      @owner={{@view.rootId}}
      @icon={{ArrowLeft}}
      @label={{t messages.panZoomPanLeft}}
      @action={{@view.panLeft}}
      @part="pan-left"
      @disabled={{@view.args.disabled}}
    />
    <ToolButton
      @item={{bar.item}}
      @owner={{@view.rootId}}
      @icon={{ArrowUp}}
      @label={{t messages.panZoomPanUp}}
      @action={{@view.panUp}}
      @part="pan-up"
      @disabled={{@view.args.disabled}}
    />
    <ToolButton
      @item={{bar.item}}
      @owner={{@view.rootId}}
      @icon={{ArrowDown}}
      @label={{t messages.panZoomPanDown}}
      @action={{@view.panDown}}
      @part="pan-down"
      @disabled={{@view.args.disabled}}
    />
    <ToolButton
      @item={{bar.item}}
      @owner={{@view.rootId}}
      @icon={{ArrowRight}}
      @label={{t messages.panZoomPanRight}}
      @action={{@view.panRight}}
      @part="pan-right"
      @disabled={{@view.args.disabled}}
    />
    <ToolButton
      @item={{bar.item}}
      @owner={{@view.rootId}}
      @icon={{Maximize}}
      @label={{t messages.panZoomFit}}
      @action={{@view.fit}}
      @part="fit"
      @disabled={{@view.args.disabled}}
    />
    <ToolButton
      @item={{bar.item}}
      @owner={{@view.rootId}}
      @icon={{RotateCcw}}
      @label={{t messages.panZoomReset}}
      @action={{@view.reset}}
      @part="reset"
      @disabled={{@view.args.disabled}}
    />
    {{yield bar}}
  </RovingToolbar>
</template>
