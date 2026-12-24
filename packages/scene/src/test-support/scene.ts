import { Harness } from '@ember-joinery/test-support'

/**
 * Drives a `<Scene>` from `@ember-joinery/scene`. It reads whether the scene draws with WebGL
 * or shows its fallback. It does not read pixels: a test checks the camera (`applyCamera`) and
 * the fallback, not the drawing.
 *
 *   const scene = new SceneHarness('chair')
 *   assert.true(scene.hasFallback)
 *   assert.strictEqual(scene.fallbackText, '3D view is not available. …')
 */
export class SceneHarness extends Harness {
  static override component = 'scene'

  /** Whether it draws with WebGL. */
  get isAvailable(): boolean {
    return this.element.getAttribute('data-jn-webgl') === 'true'
  }

  /** Whether it shows the fallback in place of the drawing. */
  get hasFallback(): boolean {
    return this.queryPart('fallback') !== null
  }

  /** The fallback's text, or `''` while it draws. */
  get fallbackText(): string {
    return this.queryPart('fallback')?.textContent?.replace(/\s+/g, ' ').trim() ?? ''
  }

  /** The canvas it draws on. Throws while it shows the fallback. */
  get canvas(): HTMLCanvasElement {
    return this.part<HTMLCanvasElement>('canvas')
  }
}
