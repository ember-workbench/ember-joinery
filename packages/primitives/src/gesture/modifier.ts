import { modifier } from 'ember-modifier'
import type { GestureMachine } from './machine.ts'
import type { Camera2D } from './camera.ts'

export interface GestureOptions {
  /** Do not open the context menu on the view, so a right-button drag can pan. Default false. */
  preventContextMenu?: boolean
  /** No gestures while it is true. */
  disabled?: boolean
}

/**
 * Feeds an element's pointer and wheel events to a `GestureMachine`. It captures each
 * pointer, so a drag goes on outside the element, and sets `touch-action: none`, so the
 * browser does not scroll or zoom the page under a touch gesture.
 *
 *   <div {{gesture this.gestures}}>…</div>
 */
export const gesture = modifier(
  (element: HTMLElement, [machine]: [GestureMachine], options: GestureOptions) => {
    const previousTouchAction = element.style.touchAction
    element.style.touchAction = 'none'

    const down = (event: PointerEvent) => {
      if (options.disabled) return
      if (event.pointerType === 'mouse' && event.button > 2) return
      try {
        element.setPointerCapture(event.pointerId)
      } catch {
        // A pointer the browser does not know (a synthetic event) can't be captured.
      }
      machine.pointerDown(event)
    }
    const move = (event: PointerEvent) => machine.pointerMove(event)
    const up = (event: PointerEvent) => machine.pointerUp(event)
    const wheel = (event: WheelEvent) => {
      if (options.disabled) return
      event.preventDefault()
      machine.wheel(event)
    }
    const contextMenu = (event: Event) => {
      if (options.preventContextMenu) event.preventDefault()
    }

    element.addEventListener('pointerdown', down)
    element.addEventListener('pointermove', move)
    element.addEventListener('pointerup', up)
    element.addEventListener('pointercancel', up)
    element.addEventListener('lostpointercapture', up)
    element.addEventListener('wheel', wheel, { passive: false })
    element.addEventListener('contextmenu', contextMenu)
    return () => {
      element.style.touchAction = previousTouchAction
      element.removeEventListener('pointerdown', down)
      element.removeEventListener('pointermove', move)
      element.removeEventListener('pointerup', up)
      element.removeEventListener('pointercancel', up)
      element.removeEventListener('lostpointercapture', up)
      element.removeEventListener('wheel', wheel)
      element.removeEventListener('contextmenu', contextMenu)
    }
  },
)

/**
 * Sets a 2D camera's transform on the element through the CSSOM, which a strict Content
 * Security Policy allows (an inline `style` attribute it does not): `translate(x, y)
 * scale(zoom)`, from the element's top left corner.
 */
export const transform2D = modifier((element: HTMLElement, [state]: [Camera2D]) => {
  element.style.transform = `translate(${state.x}px, ${state.y}px) scale(${state.zoom})`
})

/** Hands the element to `register` when it is inserted, and `null` when it is removed. */
export const elementRef = modifier(
  (element: HTMLElement, [register]: [(element: HTMLElement | null) => void]) => {
    register(element)
    return () => register(null)
  },
)
