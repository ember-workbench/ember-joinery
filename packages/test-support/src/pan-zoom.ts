import { click, focus } from '@ember/test-helpers'
import { Harness } from './harness.ts'
import { pressKey, type KeyModifiers } from './focus.ts'
import { drag, pinch, wheel, type PointerOptions } from './-private/gesture.ts'

/** A pan and zoom view's state: its offset in CSS pixels and its zoom. */
export interface PanZoomReading {
  x: number
  y: number
  zoom: number
}

/** The toolbar's buttons, by part name. */
export type PanZoomButton =
  'zoom-in' | 'zoom-out' | 'pan-left' | 'pan-right' | 'pan-up' | 'pan-down' | 'fit' | 'reset'

/** Reads `translate(Xpx, Ypx) scale(Z)` back into numbers. */
function parseTransform(transform: string): PanZoomReading {
  const match = /translate\((-?[\d.e+-]+)px,\s*(-?[\d.e+-]+)px\)\s*scale\((-?[\d.e+-]+)\)/.exec(
    transform,
  )
  if (!match) return { x: 0, y: 0, zoom: 1 }
  return { x: Number(match[1]), y: Number(match[2]), zoom: Number(match[3]) }
}

/**
 * Drives a `<PanZoom>` from `@ember-joinery/ember`: its view, which takes the drag, the wheel
 * and the keys, and its toolbar.
 *
 *   const plan = new PanZoomHarness()
 *   await plan.press('+')
 *   assert.strictEqual(plan.zoom, 1.25)
 *   await plan.clickButton('reset')
 */
export class PanZoomHarness extends Harness {
  static override component = 'pan-zoom'

  /** The view: the area that takes the gestures and the keys. */
  get viewport(): HTMLElement {
    return this.part('viewport')
  }

  /** The content that moves. */
  get content(): HTMLElement {
    return this.part('content')
  }

  /** The toolbar. */
  get toolbar(): HTMLElement {
    return this.part('toolbar')
  }

  /** One of the toolbar's buttons. */
  button(name: PanZoomButton): HTMLButtonElement {
    return this.part<HTMLButtonElement>(name)
  }

  /** The state, read from the content's transform. */
  get state(): PanZoomReading {
    return parseTransform(this.content.style.transform)
  }

  get zoom(): number {
    return this.state.zoom
  }

  /** The text of the zoom level, such as `Zoom 125%`. */
  get zoomLevel(): string {
    return this.part('zoom-level').textContent?.trim() ?? ''
  }

  /** The view's accessible name. */
  get label(): string | null {
    return this.viewport.getAttribute('aria-label')
  }

  /** The instructions that describe the view. */
  get instructions(): string {
    const id = this.viewport.getAttribute('aria-describedby')
    return (id && document.getElementById(id)?.textContent?.trim()) || ''
  }

  get isDisabled(): boolean {
    return this.element.hasAttribute('data-disabled')
  }

  /** Focuses the view and presses `key` on it. Returns whether the view used the key. */
  async press(key: string, modifiers?: KeyModifiers): Promise<boolean> {
    await focus(this.viewport)
    return pressKey(key, modifiers)
  }

  /** Clicks one of the toolbar's buttons. */
  async clickButton(name: PanZoomButton): Promise<void> {
    await click(this.button(name))
  }

  /** Drags the view by (`dx`, `dy`) CSS pixels and lets go. */
  async drag(dx: number, dy: number, options?: PointerOptions): Promise<void> {
    await drag(this.viewport, dx, dy, options)
  }

  /** Turns the wheel over the view's centre: a negative `deltaY` zooms in. */
  async wheel(deltaY: number): Promise<void> {
    await wheel(this.viewport, deltaY)
  }

  /** Two touch pointers pinch from `span` to `toSpan` pixels apart, across the view's centre. */
  async pinch(span: number, toSpan: number): Promise<void> {
    await pinch(this.viewport, span, toSpan)
  }
}
