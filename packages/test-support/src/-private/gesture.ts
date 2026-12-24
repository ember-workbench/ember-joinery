import { settled } from '@ember/test-helpers'

/** Where a pointer is, in client coordinates. */
export interface ClientPoint {
  clientX: number
  clientY: number
}

/** What the pointer that drags is: its button, its id, Shift. */
export interface PointerOptions {
  /** 0 the main button, 1 the middle, 2 the right. Default 0. */
  button?: number
  pointerId?: number
  pointerType?: 'mouse' | 'pen' | 'touch'
  shiftKey?: boolean
}

/** Sends one pointer event, as a pointer does. */
export function pointer(
  target: Element,
  type: string,
  { clientX, clientY }: ClientPoint,
  { button = 0, pointerId = 1, pointerType = 'mouse', shiftKey = false }: PointerOptions = {},
): void {
  target.dispatchEvent(
    new PointerEvent(type, {
      bubbles: true,
      cancelable: true,
      composed: true,
      pointerId,
      pointerType,
      isPrimary: pointerId === 1,
      button,
      buttons: type === 'pointerup' ? 0 : 1 << [0, 2, 1][button]!,
      clientX,
      clientY,
      shiftKey,
    }),
  )
}

/** The centre of an element, in client coordinates. */
export function centerOf(element: Element): ClientPoint {
  const box = element.getBoundingClientRect()
  return { clientX: box.left + box.width / 2, clientY: box.top + box.height / 2 }
}

/**
 * Presses the element at its centre, moves the pointer by (`dx`, `dy`) in `steps` moves, and
 * lets go.
 */
export async function drag(
  element: Element,
  dx: number,
  dy: number,
  options: PointerOptions & { steps?: number } = {},
): Promise<void> {
  const { steps = 2, ...pointerOptions } = options
  const start = centerOf(element)
  pointer(element, 'pointerdown', start, pointerOptions)
  await settled()
  for (let step = 1; step <= steps; step++) {
    const point = {
      clientX: start.clientX + (dx * step) / steps,
      clientY: start.clientY + (dy * step) / steps,
    }
    pointer(element, 'pointermove', point, pointerOptions)
    await settled()
  }
  pointer(
    element,
    'pointerup',
    { clientX: start.clientX + dx, clientY: start.clientY + dy },
    pointerOptions,
  )
  await settled()
}

/**
 * Two pointers go down `span` pixels apart, across the element's centre, and move apart (or
 * together) to `toSpan` pixels, as a pinch does.
 */
export async function pinch(element: Element, span: number, toSpan: number): Promise<void> {
  const { clientX, clientY } = centerOf(element)
  const at = (half: number, id: number): ClientPoint => ({
    clientX: clientX + (id === 1 ? -half : half),
    clientY,
  })
  for (const id of [1, 2]) {
    pointer(element, 'pointerdown', at(span / 2, id), { pointerId: id, pointerType: 'touch' })
    await settled()
  }
  pointer(element, 'pointermove', at(toSpan / 2, 2), { pointerId: 2, pointerType: 'touch' })
  await settled()
  pointer(element, 'pointermove', at(toSpan / 2, 1), { pointerId: 1, pointerType: 'touch' })
  await settled()
  for (const id of [2, 1]) {
    pointer(element, 'pointerup', at(toSpan / 2, id), { pointerId: id, pointerType: 'touch' })
    await settled()
  }
}

/** Turns the wheel over the element's centre by `deltaY` pixels: negative zooms in. */
export async function wheel(element: Element, deltaY: number): Promise<void> {
  element.dispatchEvent(
    new WheelEvent('wheel', {
      bubbles: true,
      cancelable: true,
      deltaY,
      deltaMode: 0,
      ...centerOf(element),
    }),
  )
  await settled()
}
