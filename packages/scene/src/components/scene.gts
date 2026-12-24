import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { buildWaiter } from '@ember/test-waiters'
import { modifier } from 'ember-modifier'
import { PerspectiveCamera, Scene as ThreeScene, WebGLRenderer } from 'three'
import { DEFAULT_CAMERA_3D, type Camera3D } from '@ember-joinery/primitives/gesture'
import { t } from '@ember-joinery/primitives/i18n'
import { applyCamera, fitCamera } from '../camera.ts'
import { hasWebGL } from '../webgl.ts'
import { messages } from '../messages.ts'

const waiter = buildWaiter('@ember-joinery/scene:fallback')

/** What a scene needs of its renderer: a `WebGLRenderer`, or a stand-in in a test. */
export interface SceneRenderer {
  setPixelRatio(ratio: number): void
  setSize(width: number, height: number, updateStyle?: boolean): void
  render(scene: ThreeScene, camera: PerspectiveCamera): void
  dispose(): void
}

/** Makes the renderer for a scene's canvas. Throw to show the fallback. */
export type CreateRenderer = (canvas: HTMLCanvasElement) => SceneRenderer

const createWebGLRenderer: CreateRenderer = canvas =>
  new WebGLRenderer({ canvas, antialias: true, alpha: true })

export interface SceneSignature {
  Args: {
    /** The Three.js scene to draw. Default an empty scene. */
    scene?: ThreeScene
    /** The camera's state, from `CameraControls` (`cc.state`). */
    state?: Camera3D
    /** The text shown when WebGL is not available. Default a translated message. */
    fallback?: string
    /** The camera's vertical field of view, in degrees. Default 50. */
    fov?: number
    /** The drawing's accessible name. Without it, the canvas is hidden from assistive technology. */
    label?: string
    /**
     * Makes the renderer. Default a `WebGLRenderer` on the canvas, when the browser has WebGL.
     * Tests pass a stand-in.
     */
    createRenderer?: CreateRenderer
    /** Called after each frame it draws, with its camera. */
    onRender?: (camera: PerspectiveCamera) => void
    /** Its name, for its harness (`data-test-jn-name`). */
    name?: string
  }
  Element: HTMLDivElement
}

/**
 * A Three.js scene, drawn with WebGL, whose camera follows a `Camera3D`. Put it in the view of
 * `CameraControls`: the controls move the camera, and the scene draws a frame for each change
 * and each resize. When the browser has no WebGL, it shows a fallback message in its place, and
 * the controls stay.
 *
 *   <CameraControls @label="Chair" as |cc|>
 *     <cc.View class="h-80"><Scene @scene={{this.scene}} @state={{cc.state}} /></cc.View>
 *     <cc.Toolbar />
 *   </CameraControls>
 */
export default class Scene extends Component<SceneSignature> {
  camera = new PerspectiveCamera(50, 1, 0.1, 1000)
  #empty = new ThreeScene()
  #renderer: SceneRenderer | null = null
  #size: [number, number] = [0, 0]

  /** The renderer could not be made: no WebGL after all. */
  @tracked failed = false

  /** Whether it can draw: asked once, unless a test gives its own renderer. */
  readonly #supported = this.args.createRenderer ? true : hasWebGL()

  get isAvailable(): boolean {
    return this.#supported && !this.failed
  }

  get scene(): ThreeScene {
    return this.args.scene ?? this.#empty
  }

  get state(): Camera3D {
    return this.args.state ?? DEFAULT_CAMERA_3D
  }

  /** Draws one frame. */
  draw(): void {
    const renderer = this.#renderer
    if (!renderer) return
    this.camera.fov = this.args.fov ?? 50
    this.camera.updateProjectionMatrix()
    applyCamera(this.camera, this.state)
    renderer.render(this.scene, this.camera)
    this.args.onRender?.(this.camera)
  }

  /**
   * Sizes the renderer and the camera to the canvas. Whether it changed: the observer's first
   * call repeats the size the mount set.
   */
  fit(canvas: HTMLCanvasElement): boolean {
    const { clientWidth: width, clientHeight: height } = canvas
    if (!this.#renderer || !(width > 0 && height > 0)) return false
    if (width === this.#size[0] && height === this.#size[1]) return false
    this.#size = [width, height]
    this.#renderer.setSize(width, height, false)
    fitCamera(this.camera, width, height)
    return true
  }

  /** Makes the renderer once, on the canvas, and follows the canvas's size. */
  mount = modifier((canvas: HTMLCanvasElement) => {
    const create = this.args.createRenderer ?? createWebGLRenderer
    try {
      this.#renderer = create(canvas)
    } catch {
      // Not during this render: the fallback replaces the canvas on the next one.
      const token = waiter.beginAsync()
      void Promise.resolve().then(() => {
        if (!this.isDestroying && !this.isDestroyed) this.failed = true
        waiter.endAsync(token)
      })
      return
    }
    this.#renderer.setPixelRatio(window.devicePixelRatio || 1)
    // It reads no state here, so a new state draws a frame (below) and does not make a new
    // renderer.
    const observer = new ResizeObserver(() => {
      if (this.fit(canvas)) this.draw()
    })
    observer.observe(canvas)
    this.fit(canvas)
    return () => {
      observer.disconnect()
      this.#renderer?.dispose()
      this.#renderer = null
      this.#size = [0, 0]
    }
  })

  /** Draws a frame whenever the state, the scene or the field of view changes. */
  frame = modifier((_canvas: HTMLCanvasElement, [_state, _scene, _fov]: unknown[]) => {
    this.draw()
  })

  <template>
    <div
      class="jn-scene"
      data-slot="scene"
      data-test-jn="scene"
      data-test-jn-name={{@name}}
      data-jn-webgl={{if this.isAvailable "true" "false"}}
      ...attributes
    >
      {{#if this.isAvailable}}
        <canvas
          class="jn-scene-canvas"
          data-slot="scene-canvas"
          data-test-jn-part="canvas"
          role={{if @label "img"}}
          aria-label={{@label}}
          aria-hidden={{if @label undefined "true"}}
          {{this.mount}}
          {{this.frame this.state this.scene @fov}}
        ></canvas>
      {{else}}
        <p class="jn-scene-fallback" data-slot="scene-fallback" data-test-jn-part="fallback">
          {{#if @fallback}}{{@fallback}}{{else}}{{t messages.fallback}}{{/if}}
        </p>
      {{/if}}
    </div>
  </template>
}
