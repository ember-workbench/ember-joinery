import { buildWaiter } from '@ember/test-waiters'
import { modifier } from 'ember-modifier'
import { drawImageEdit } from './render.ts'
import type { CropRect, ImageEdit } from './edit.ts'

const waiter = buildWaiter('@ember-joinery/primitives:image-edit')

/**
 * Runs `callback` once the current render is over, and holds the test waiter until then. A
 * change that a render makes shows in a render of its own, right after.
 */
export function afterImageEditRender(callback: () => void): void {
  const token = waiter.beginAsync()
  queueMicrotask(() => {
    try {
      callback()
    } finally {
      waiter.endAsync(token)
    }
  })
}

/**
 * Draws an image with its edits on a `<canvas>` (the whole oriented image, filters and marks),
 * and again whenever either changes.
 *
 *   <canvas {{paintImageEdit this.image this.edit}}></canvas>
 */
export const paintImageEdit = modifier(
  (
    canvas: HTMLCanvasElement,
    [image, edit]: [CanvasImageSource | undefined, ImageEdit | undefined],
  ) => {
    if (image && edit) drawImageEdit(canvas, image, edit)
  },
)

/**
 * Places an absolutely positioned element over a `width` × `height` image, on `rect` of it, in
 * percentages, so it follows the image at any size. Through the CSSOM, which a strict Content
 * Security Policy allows.
 *
 *   <div class="absolute" {{placeRect this.edit.crop 640 480}}></div>
 */
export const placeRect = modifier(
  (element: HTMLElement, [rect, width, height]: [CropRect, number, number]) => {
    element.style.left = `${(rect.x / width) * 100}%`
    element.style.top = `${(rect.y / height) * 100}%`
    element.style.width = `${(rect.width / width) * 100}%`
    element.style.height = `${(rect.height / height) * 100}%`
  },
)

/**
 * Sizes an element to `width` × `height` CSS pixels, and sets `--jn-image-editor-zoom` on it to
 * the zoom of the view it is in, so that its handles can keep their size on screen.
 */
export const sizeImageStage = modifier(
  (element: HTMLElement, [width, height, zoom]: [number, number, number?]) => {
    element.style.width = `${width}px`
    element.style.height = `${height}px`
    element.style.setProperty('--jn-image-editor-zoom', String(zoom || 1))
  },
)

/**
 * Calls `callback` after the render that inserts the element, and after each render that
 * changes one of the other arguments: to load a new source, or to fit a view to new content.
 *
 *   <div {{afterRenderOf (fn this.load @src) @src}}>
 */
export const afterRenderOf = modifier(
  (_element: Element, [callback, ...keys]: [() => void, ...unknown[]]) => {
    void keys
    afterImageEditRender(callback)
  },
)
