import { click, focus } from '@ember/test-helpers'
import { Harness } from './harness.ts'
import { pressKey, type KeyModifiers } from './focus.ts'
import { drag, pinch, wheel, type PointerOptions } from './-private/gesture.ts'

/** A 3D camera's state, as camera controls show it. */
export interface CameraControlsReading {
  target: [number, number, number]
  azimuth: number
  elevation: number
  distance: number
}

/** The toolbar's buttons, by part name. Presets are `preset(name)`. */
export type CameraControlsButton =
  | 'orbit-left'
  | 'orbit-right'
  | 'orbit-up'
  | 'orbit-down'
  | 'pan-left'
  | 'pan-right'
  | 'pan-up'
  | 'pan-down'
  | 'zoom-in'
  | 'zoom-out'
  | 'reset'

/**
 * Drives `<CameraControls>` from `@ember-joinery/ember`: its view, which takes the drag, the
 * wheel and the keys, and its toolbar. It reads the state from the view, so it needs no
 * renderer.
 *
 *   const camera = new CameraControlsHarness()
 *   await camera.press('ArrowRight')
 *   assert.strictEqual(camera.state.azimuth, 45)
 *   await camera.choosePreset('top')
 */
export class CameraControlsHarness extends Harness {
  static override component = 'camera-controls'

  /** The view: the area that takes the gestures and the keys. */
  get view(): HTMLElement {
    return this.part('view')
  }

  get toolbar(): HTMLElement {
    return this.part('toolbar')
  }

  /** One of the toolbar's buttons. */
  button(name: CameraControlsButton): HTMLButtonElement {
    return this.part<HTMLButtonElement>(name)
  }

  /** A preset's button, by its name (`front`, `top`, `side`, or yours). */
  preset(name: string): HTMLButtonElement {
    return this.part<HTMLButtonElement>('preset', name)
  }

  /** The presets' names, in order. */
  get presets(): string[] {
    return this.values('preset')
  }

  /** The state, read from the view's `data-jn-*` attributes. */
  get state(): CameraControlsReading {
    const view = this.view
    const number = (name: string) => Number(view.getAttribute(`data-jn-${name}`))
    const target = (view.getAttribute('data-jn-target') ?? '0,0,0').split(',').map(Number)
    return {
      target: target as [number, number, number],
      azimuth: number('azimuth'),
      elevation: number('elevation'),
      distance: number('distance'),
    }
  }

  /** The state as text, as a screen reader reads it. */
  get description(): string {
    return this.part('state').textContent?.trim() ?? ''
  }

  /** The view's accessible name. */
  get label(): string | null {
    return this.view.getAttribute('aria-label')
  }

  get isDisabled(): boolean {
    return this.element.hasAttribute('data-disabled')
  }

  /** Focuses the view and presses `key` on it. Returns whether the view used the key. */
  async press(key: string, modifiers?: KeyModifiers): Promise<boolean> {
    await focus(this.view)
    return pressKey(key, modifiers)
  }

  async clickButton(name: CameraControlsButton): Promise<void> {
    await click(this.button(name))
  }

  async choosePreset(name: string): Promise<void> {
    await click(this.preset(name))
  }

  /**
   * Drags the view by (`dx`, `dy`) CSS pixels and lets go: it turns the camera, or pans with
   * `{ button: 2 }` or `{ shiftKey: true }`.
   */
  async drag(dx: number, dy: number, options?: PointerOptions): Promise<void> {
    await drag(this.view, dx, dy, options)
  }

  /** Turns the wheel over the view: a negative `deltaY` zooms in. */
  async wheel(deltaY: number): Promise<void> {
    await wheel(this.view, deltaY)
  }

  /** Two touch pointers pinch from `span` to `toSpan` pixels apart. */
  async pinch(span: number, toSpan: number): Promise<void> {
    await pinch(this.view, span, toSpan)
  }
}
