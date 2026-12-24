import { assert } from '@ember/debug'
import { buildWaiter, waitForPromise } from '@ember/test-waiters'
import {
  arrow as arrowMiddleware,
  autoUpdate,
  computePosition,
  hide,
  limitShift,
  offset,
  shift,
  size,
  type ComputePositionReturn,
  type Middleware,
  type MiddlewareData,
  type Placement,
  type VirtualElement,
} from '@floating-ui/dom'
import { ignoreROError } from '../resize-observer.ts'
import { exposeMetadata, flipTo, originFor, transformOrigin, type ArrowSize } from './middleware.ts'
import {
  anchorMode,
  isVertical,
  placementOf,
  resolve,
  sideAndAlign,
  type Align,
  type AnchorData,
  type AnchorMode,
  type AnchorOptions,
  type AnchorReference,
  type ResolvedOptions,
  type Side,
} from './options.ts'
import { isFunction, isNumber, isString, isUndefined } from '@sindresorhus/is'

const waiter = buildWaiter('@ember-joinery/primitives:anchor')

/** The custom properties a floating element gets, for its styles to use. */
export const ANCHOR_PROPERTIES = {
  /** The room between the anchor and the viewport's edge, across and along the side. */
  availableWidth: '--jn-anchor-available-width',
  availableHeight: '--jn-anchor-available-height',
  /** The anchor's size, to make a menu as wide as its trigger. */
  width: '--jn-anchor-width',
  height: '--jn-anchor-height',
  /** Where the element grows from: the arrow's tip, or the edge facing the anchor. */
  transformOrigin: '--jn-anchor-transform-origin',
} as const

const OPPOSITE: Record<Side, Side> = { top: 'bottom', right: 'left', bottom: 'top', left: 'right' }

/** Inline styles set on an element, with the values they replaced, to put back afterwards. */
class Styles {
  readonly element: HTMLElement | SVGElement
  readonly #saved = new Map<string, [value: string, priority: string]>()
  readonly #hadAttribute: boolean

  constructor(element: HTMLElement | SVGElement) {
    this.element = element
    this.#hadAttribute = element.hasAttribute('style')
  }

  set(property: string, value: string): void {
    const style = this.element.style
    if (!this.#saved.has(property)) {
      this.#saved.set(property, [
        style.getPropertyValue(property),
        style.getPropertyPriority(property),
      ])
    }
    if (style.getPropertyValue(property) !== value) style.setProperty(property, value)
  }

  /** Puts them back, last set first, so a shorthand (`margin`) goes after its longhands. */
  restore(): void {
    const style = this.element.style
    for (const [property, [value, priority]] of [...this.#saved].reverse()) {
      if (value) style.setProperty(property, value, priority)
      else style.removeProperty(property)
    }
    this.#saved.clear()
    if (!this.#hadAttribute && !style.length) {
      // Chrome copies inline styles to the attribute only when it is read. Read it first, or the
      // copy comes after the remove and leaves `style=""`.
      void this.element.getAttribute('style')
      this.element.removeAttribute('style')
    }
  }
}

/** Attributes set on an element, with their old values, to put back afterwards. */
class Attributes {
  readonly element: Element
  readonly #saved = new Map<string, string | null>()

  constructor(element: Element) {
    this.element = element
  }

  set(name: string, value: string): void {
    if (!this.#saved.has(name)) this.#saved.set(name, this.element.getAttribute(name))
    if (this.element.getAttribute(name) !== value) this.element.setAttribute(name, value)
  }

  restore(): void {
    for (const [name, value] of this.#saved) {
      if (value === null) this.element.removeAttribute(name)
      else this.element.setAttribute(name, value)
    }
    this.#saved.clear()
  }
}

function isDisplayed(element: Element): boolean {
  return element.isConnected && element.getClientRects().length > 0
}

/** The properties anchoring places an element with: its inset, its margins and its visibility. */
const PLACING = /^(?:left|top|right|bottom|inset|margin|visibility)/

/**
 * Cuts short any transition of the element's own that would slide it into its place. Radix
 * places a wrapper, which has no transitions; Joinery places the element itself, and upstream's
 * classes give it a `transition-duration` (`duration-100`, for its animation) with
 * `transition-property` left at its initial `all`. Its other transitions carry on.
 */
function arrive(element: HTMLElement): void {
  if (!isFunction(element.getAnimations) || isUndefined(globalThis.CSSTransition)) return
  // getAnimations() brings the style up to date first, so it sees the transitions just started.
  for (const animation of element.getAnimations()) {
    if (animation instanceof CSSTransition && PLACING.test(animation.transitionProperty)) {
      animation.cancel()
    }
  }
}

/** The anchor's size, as the floating element's custom properties. */
function setAnchorSize(styles: Styles, size: { width: number; height: number }): void {
  styles.set(ANCHOR_PROPERTIES.width, `${size.width}px`)
  styles.set(ANCHOR_PROPERTIES.height, `${size.height}px`)
}

function isRTL(element: Element): boolean {
  return getComputedStyle(element).direction === 'rtl'
}

function arrowSizeOf(arrow: HTMLElement | null): ArrowSize {
  return arrow ? { width: arrow.offsetWidth, height: arrow.offsetHeight } : { width: 0, height: 0 }
}

function lookUp(reference: AnchorReference): Element | VirtualElement {
  if (!isString(reference)) return reference
  const found = document.querySelector(reference)
  assert(`Joinery: anchorTo found no element for the selector \`${reference}\``, found)
  return found
}

interface Placed {
  placement: Placement
  x: number
  y: number
  arrow?: MiddlewareData['arrow']
  referenceHidden?: boolean
  available: { width: number; height: number }
  reference: { x: number; y: number; width: number; height: number }
  floating: { width: number; height: number }
  metadata?: AnchorData
}

/** What both modes work on: the two elements, the options, and what was set on them. */
interface Anchored {
  floating: HTMLElement
  reference: Element | VirtualElement
  resolved: ResolvedOptions
  mode: AnchorMode
  styles: Styles
  attributes: Attributes
  arrowStyles: Styles | undefined
}

const ARROW_ORIGIN: Record<Side, string> = {
  top: '',
  right: '0 0',
  bottom: 'center 0',
  left: '100% 0',
}

const ARROW_TRANSFORM: Record<Side, string> = {
  top: 'translateY(100%)',
  right: 'translateY(50%) rotate(90deg) translateX(-50%)',
  bottom: 'rotate(180deg)',
  left: 'translateY(50%) rotate(-90deg) translateX(50%)',
}

/** As Radix's PopperArrow: on the edge facing the anchor, its bottom towards the anchor. */
function placeArrow(styles: Styles, side: Side, arrow: Placed['arrow']): void {
  const { x, y, centerOffset } = arrow ?? {}
  styles.set('position', 'absolute')
  styles.set('left', x != null ? `${x}px` : '')
  styles.set('top', y != null ? `${y}px` : '')
  styles.set('right', '')
  styles.set('bottom', '')
  styles.set(OPPOSITE[side], '0')
  styles.set('transform-origin', ARROW_ORIGIN[side])
  styles.set('transform', ARROW_TRANSFORM[side])
  styles.set('visibility', centerOffset !== 0 ? 'hidden' : '')
}

/** What `setData` hears where Floating UI didn't work it out. */
function dataOf(
  { resolved, mode }: Anchored,
  placed: Placed,
  transformOrigin: { x: string; y: string },
): AnchorData {
  const { arrow, referenceHidden } = placed
  return {
    mode,
    x: placed.x,
    y: placed.y,
    placement: placed.placement,
    initialPlacement: placementOf(resolved.side, resolved.align),
    strategy: resolved.strategy,
    middlewareData: {
      ...(arrow ? { arrow } : {}),
      transformOrigin,
      ...(referenceHidden !== undefined ? { hide: { referenceHidden } } : {}),
    },
    rects: {
      reference: placed.reference,
      floating: { x: 0, y: 0, ...placed.floating },
    },
  }
}

/** What both modes do once they know where the element went: its data, variables and arrow. */
function applyPlaced(anchored: Anchored, placed: Placed, arrowSize: ArrowSize): void {
  const { floating, resolved, styles, attributes, arrowStyles } = anchored
  const [side, align] = sideAndAlign(placed.placement)
  attributes.set('data-side', side)
  attributes.set('data-align', align)

  const origin = originFor(placed.placement, placed.floating, placed.arrow, arrowSize)
  styles.set(ANCHOR_PROPERTIES.availableWidth, `${placed.available.width}px`)
  styles.set(ANCHOR_PROPERTIES.availableHeight, `${placed.available.height}px`)
  setAnchorSize(styles, placed.reference)
  styles.set(ANCHOR_PROPERTIES.transformOrigin, `${origin.x} ${origin.y}`)

  if (arrowStyles) placeArrow(arrowStyles, side, placed.arrow)
  resolved.setData?.(placed.metadata ?? dataOf(anchored, placed, origin))
  arrive(floating)
}

/** `position-area` for a side and alignment, in physical terms. */
function positionArea(side: Side, align: Align, rtl: boolean): string {
  if (align === 'center') return side
  if (isVertical(side)) {
    const left = (align === 'start') !== rtl
    return `${side} ${left ? 'span-right' : 'span-left'}`
  }
  return `${side} ${align === 'start' ? 'span-bottom' : 'span-top'}`
}

/** The fallbacks Floating UI's flip tries, in its order, as `position-try-fallbacks`. */
function tryFallbacks(resolved: ResolvedOptions): string {
  if (!resolved.avoidCollisions) return 'none'
  const { mainAxis = true, crossAxis = true, flipAlignment = true } = resolved.flipOptions
  const vertical = isVertical(resolved.side)
  const flipSide = vertical ? 'flip-block' : 'flip-inline'
  const flipAlign = vertical ? 'flip-inline' : 'flip-block'
  const tries: string[] = []
  const aligned = resolved.align !== 'center' && flipAlignment && crossAxis !== false
  if (aligned) tries.push(flipAlign)
  if (mainAxis !== false) tries.push(flipSide)
  if (aligned && mainAxis !== false) tries.push(`${flipSide} ${flipAlign}`)
  return tries.length ? tries.join(', ') : 'none'
}

let anchorNames = 0

/** Adds a name to the reference's `anchor-name` list (it may already anchor other elements). */
function addAnchorName(reference: HTMLElement | SVGElement, name: string): () => void {
  const style = reference.style
  const names = (style.getPropertyValue('anchor-name') || '')
    .split(',')
    .map(each => each.trim())
    .filter(each => each && each !== 'none')
  style.setProperty('anchor-name', [...names, name].join(', '))
  return () => {
    const rest = (style.getPropertyValue('anchor-name') || '')
      .split(',')
      .map(each => each.trim())
      .filter(each => each && each !== name && each !== 'none')
    if (rest.length) style.setProperty('anchor-name', rest.join(', '))
    else style.removeProperty('anchor-name')
  }
}

function viewport(): { width: number; height: number } {
  const root = document.documentElement
  return { width: root.clientWidth, height: root.clientHeight }
}

function paddingOf(padding: ResolvedOptions['padding']) {
  if (isNumber(padding)) {
    return { top: padding, right: padding, bottom: padding, left: padding }
  }
  return { top: 0, right: 0, bottom: 0, left: 0, ...padding }
}

/** The side of the reference that the element's centre is on. */
function measureSide(vertical: boolean, reference: DOMRect, floating: DOMRect): Side {
  if (vertical) {
    const below = floating.top + floating.height / 2 >= reference.top + reference.height / 2
    return below ? 'bottom' : 'top'
  }
  const after = floating.left + floating.width / 2 >= reference.left + reference.width / 2
  return after ? 'right' : 'left'
}

/** The edge the element lines up with: a fallback may have flipped the alignment. */
function measureAlign(
  { side, align, crossAxis }: ResolvedOptions,
  reference: DOMRect,
  floating: DOMRect,
  rtl: boolean,
): Align {
  if (align === 'center') return align
  const vertical = isVertical(side)
  // An offset along the side counts from that edge, inward, before and after a flip.
  const inward = align === 'end' ? -crossAxis : crossAxis
  const nearStart = vertical
    ? Math.abs(floating.left - reference.left - inward)
    : Math.abs(floating.top - reference.top - inward)
  const nearEnd = vertical
    ? Math.abs(floating.right - reference.right + inward)
    : Math.abs(floating.bottom - reference.bottom + inward)
  if (nearStart === nearEnd) return align
  // For top and bottom, the physical start (left) is the logical end in RTL.
  const physicalStart = nearStart < nearEnd
  return (vertical && rtl ? !physicalStart : physicalStart) ? 'start' : 'end'
}

/**
 * Where CSS anchor positioning put the element: the side its centre is on (after any
 * `position-try` fallback), and the edge it lines up with.
 */
function measurePlacement(
  resolved: ResolvedOptions,
  reference: DOMRect,
  floating: DOMRect,
  rtl: boolean,
): Placement {
  return placementOf(
    measureSide(isVertical(resolved.side), reference, floating),
    measureAlign(resolved, reference, floating, rtl),
  )
}

/** The arrow's offset along the edge, centred on the anchor and kept off the corners. */
function measureArrow(
  side: Side,
  reference: DOMRect,
  floating: DOMRect,
  { size, padding }: { size: ArrowSize; padding: number },
): NonNullable<MiddlewareData['arrow']> {
  const vertical = isVertical(side)
  const length = vertical ? size.width : size.height
  const extent = vertical ? floating.width : floating.height
  const ideal = vertical
    ? reference.left + reference.width / 2 - floating.left - length / 2
    : reference.top + reference.height / 2 - floating.top - length / 2
  const max = extent - length - padding
  const clamped = Math.min(Math.max(ideal, padding), Math.max(padding, max))
  const centerOffset = Math.round(ideal - clamped)
  return vertical ? { x: clamped, centerOffset } : { y: clamped, centerOffset }
}

/** The room between the anchor and the viewport's edge, on the side the element is on. */
function availableBeside(
  side: Side,
  reference: DOMRect,
  offsetAway: number,
  resolved: ResolvedOptions,
): { width: number; height: number } {
  const room = viewport()
  const padding = paddingOf(resolved.padding)
  let width = room.width - padding.left - padding.right
  let height = room.height - padding.top - padding.bottom
  if (side === 'bottom') height = room.height - reference.bottom - offsetAway - padding.bottom
  else if (side === 'top') height = reference.top - offsetAway - padding.top
  else if (side === 'right') width = room.width - reference.right - offsetAway - padding.right
  else width = reference.left - offsetAway - padding.left
  return { width: Math.max(0, width), height: Math.max(0, height) }
}

/** Shifts the element along its side, with a margin on the edge it lines up with. */
function shiftAlongSide(styles: Styles, resolved: ResolvedOptions, rtl: boolean): void {
  const { side, align, crossAxis } = resolved
  if (crossAxis === 0) return
  const vertical = isVertical(side)
  const shift = vertical && rtl ? -crossAxis : crossAxis
  const [start, end] = vertical ? ['left', 'right'] : ['top', 'bottom']
  // It spans away from the edge it lines up with.
  const atStart = positionArea(side, align, rtl).includes(`span-${end}`)
  styles.set(`margin-${atStart ? start : end}`, `${atStart ? shift : -shift}px`)
}

/** Measures where CSS put the element, and sets what follows from it. */
function placeWithCSS(anchored: Anchored, reference: Element, rtl: boolean): void {
  const { floating, resolved, styles } = anchored
  const arrowSize = arrowSizeOf(resolved.arrow)
  const offsetAway = resolved.mainAxis + arrowSize.height
  // Away from the anchor: the margin on the side facing it. The try fallbacks flip margins
  // with the position, as Floating UI's flip recomputes its offset.
  styles.set(`margin-${OPPOSITE[resolved.side]}`, `${offsetAway}px`)
  shiftAlongSide(styles, resolved, rtl)

  const referenceRect = reference.getBoundingClientRect()
  // The anchor's size first, so an element sized by it is measured at that size.
  setAnchorSize(styles, referenceRect)
  const floatingRect = floating.getBoundingClientRect()
  const placement = measurePlacement(resolved, referenceRect, floatingRect, rtl)
  const [side] = sideAndAlign(placement)
  const arrow = { size: arrowSize, padding: resolved.arrowPadding }
  const { x, y, width, height } = referenceRect
  applyPlaced(
    anchored,
    {
      placement,
      x: floatingRect.left,
      y: floatingRect.top,
      arrow: resolved.arrow ? measureArrow(side, referenceRect, floatingRect, arrow) : undefined,
      available: availableBeside(side, referenceRect, offsetAway, resolved),
      reference: { x, y, width, height },
      floating: { width: floatingRect.width, height: floatingRect.height },
    },
    arrowSize,
  )
}

/** Whether an anchoring has stopped, and what tells tests that the element is in place. */
interface Run {
  stopped: boolean
  ready: () => void
}

/** A started mode: `update` places the element again, `teardown` stops following the anchor. */
interface Started {
  update: () => void
  teardown: () => void
}

function anchorWithCSS(anchored: Anchored, reference: Element, run: Run): Started {
  const { floating, resolved, styles } = anchored
  const name = `--jn-anchor-${(anchorNames += 1)}`
  const removeName = addAnchorName(reference as HTMLElement, name)
  const rtl = isRTL(floating)

  styles.set('position', resolved.strategy)
  styles.set('inset', 'auto')
  styles.set('margin', '0')
  styles.set('position-anchor', name)
  styles.set('position-area', positionArea(resolved.side, resolved.align, rtl))
  styles.set('position-try-fallbacks', tryFallbacks(resolved))
  styles.set('position-visibility', resolved.hide ? 'anchors-visible' : 'always')

  const update = () => {
    if (run.stopped || !isDisplayed(floating)) return
    placeWithCSS(anchored, reference, rtl)
    run.ready()
  }
  const stopUpdates = autoUpdate(reference, floating, update)
  return {
    update,
    teardown: () => {
      stopUpdates()
      removeName()
    },
  }
}

type SizeApply = NonNullable<NonNullable<Parameters<typeof size>[0] & object>['apply']>

/** Floating UI's middleware for the options, in Radix's order. */
function middlewareFor(
  resolved: ResolvedOptions,
  arrowSize: ArrowSize,
  apply: SizeApply,
): Middleware[] {
  const { padding, avoidCollisions } = resolved
  const mainAxis = resolved.offsetAxes.mainAxis + arrowSize.height
  const middleware: Array<Middleware | false> = [
    offset(resolved.offset ?? { ...resolved.offsetAxes, mainAxis }),
    avoidCollisions && flipTo({ padding, ...resolved.flipOptions }),
    avoidCollisions &&
      shift({
        padding,
        limiter: resolved.sticky === 'partial' ? limitShift() : undefined,
        ...resolved.shiftOptions,
      }),
    size({ padding, apply }),
    ...resolved.middleware,
    resolved.arrow !== null &&
      arrowMiddleware({ element: resolved.arrow, padding: resolved.arrowPadding }),
    transformOrigin(arrowSize),
    resolved.hide && hide({ strategy: 'referenceHidden', padding, ...resolved.hideOptions }),
    exposeMetadata(),
  ]
  return middleware.filter((each): each is Middleware => each !== false)
}

/** Puts the element where Floating UI worked out, and sets what follows from it. */
function placeWithFloatingUI(
  anchored: Anchored,
  { x, y, placement, middlewareData }: ComputePositionReturn,
  available: Placed['available'],
  arrowSize: ArrowSize,
): void {
  const { floating, resolved, styles, mode } = anchored
  const metadata = middlewareData['metadata'] as AnchorData | undefined
  const rects = metadata?.rects ?? {
    reference: { x: 0, y: 0, width: 0, height: 0 },
    floating: { x: 0, y: 0, width: floating.offsetWidth, height: floating.offsetHeight },
  }
  styles.set('left', `${x}px`)
  styles.set('top', `${y}px`)
  const referenceHidden = middlewareData.hide?.referenceHidden
  if (resolved.hide) styles.set('visibility', referenceHidden ? 'hidden' : '')
  applyPlaced(
    anchored,
    {
      placement,
      x,
      y,
      arrow: middlewareData.arrow,
      referenceHidden,
      available,
      reference: rects.reference,
      floating: rects.floating,
      metadata: metadata && { ...metadata, x, y, placement, middlewareData, mode },
    },
    arrowSize,
  )
}

function anchorWithFloatingUI(anchored: Anchored, run: Run): Started {
  const { floating, reference, resolved, styles } = anchored
  styles.set('position', resolved.strategy)
  styles.set('inset', 'auto')
  styles.set('margin', '0')
  styles.set('top', '0')
  styles.set('left', '0')

  let latest = 0
  const update = () => {
    if (run.stopped) return
    const current = (latest += 1)
    const isStale = () => run.stopped || current !== latest
    const arrowSize = arrowSizeOf(resolved.arrow)
    // size() hands over the room it measured, for the custom properties.
    let available = { width: 0, height: 0 }
    const apply: SizeApply = ({ availableWidth, availableHeight, rects }) => {
      available = { width: availableWidth, height: availableHeight }
      if (isStale()) return
      // As Radix's Popper: the properties go on here, so an element they size has its
      // size before it is placed. When they change it, size() measures it again and the
      // middleware runs once more, so flip, shift and the alignment see its real size.
      styles.set(ANCHOR_PROPERTIES.availableWidth, `${availableWidth}px`)
      styles.set(ANCHOR_PROPERTIES.availableHeight, `${availableHeight}px`)
      setAnchorSize(styles, rects.reference)
    }
    const done = computePosition(reference, floating, {
      placement: placementOf(resolved.side, resolved.align),
      strategy: resolved.strategy,
      middleware: middlewareFor(resolved, arrowSize, apply),
    }).then(position => {
      if (isStale()) return
      placeWithFloatingUI(anchored, position, available, arrowSize)
      if (isDisplayed(floating)) run.ready()
    })
    void waitForPromise(done)
  }
  return { update, teardown: autoUpdate(reference, floating, update) }
}

/**
 * Positions `floating` against `reference` until the returned function is called: with CSS
 * anchor positioning where the browser has it (an `anchor-name` on the reference, and
 * `position-anchor`, `position-area` and `position-try-fallbacks` on the floating element), and
 * with Floating UI's `computePosition` (offset, flip, shift, size, arrow and hide) where it
 * hasn't, where the fallback is forced, or where an option needs Floating UI (see `anchorMode`).
 *
 * Either way the floating element gets `data-side` and `data-align` (where it ended up, after
 * any flip), the `--jn-anchor-*` custom properties (`ANCHOR_PROPERTIES`), and the arrow its
 * place, and `setData` hears where it went. The anchor's size is set before anything is
 * measured, and Floating UI places the element again when those properties change its size, as
 * Radix's Popper does, so an element sized by them (a menu as wide as its trigger) is placed at
 * its own size the first time. It goes straight to its place: a transition of the element's
 * own on the properties that place it is cut short. It follows the anchor as the page scrolls
 * and resizes, and the browser's "ResizeObserver loop" message, which an element sized by its
 * anchor can cause, isn't an error (`ignoreROError()`). Everything it set is put back when it
 * stops.
 *
 *   const stop = anchor(menu, trigger, { side: 'bottom', align: 'start', sideOffset: 4 })
 *
 * Tests wait for it: `settled()` resolves once the element is in place.
 */
export function anchor(
  floating: HTMLElement,
  referenceOrSelector: AnchorReference,
  options: AnchorOptions = {},
): () => void {
  const reference = lookUp(referenceOrSelector)
  assert('Joinery: an element can’t be anchored to itself', floating !== reference)
  const resolved = resolve(options)
  const mode = anchorMode(reference, options)
  const styles = new Styles(floating)
  const attributes = new Attributes(floating)
  const arrowStyles = resolved.arrow ? new Styles(resolved.arrow) : undefined
  const anchored = { floating, reference, resolved, mode, styles, attributes, arrowStyles }
  ignoreROError()
  // Before anything is measured, so an element sized by its anchor has that size from the start.
  setAnchorSize(styles, reference.getBoundingClientRect())

  let token: unknown = waiter.beginAsync()
  const run: Run = {
    stopped: false,
    ready: () => {
      if (token === undefined) return
      waiter.endAsync(token)
      token = undefined
    },
  }
  const { update, teardown } =
    mode === 'css' && reference instanceof Element
      ? anchorWithCSS(anchored, reference, run)
      : anchorWithFloatingUI(anchored, run)

  // Until the element has a box (a popover is shown once the render is over), keep tests
  // waiting, for a few frames at most.
  let frames = 0
  let frame = 0
  const waitForBox = () => {
    frame = requestAnimationFrame(() => {
      if (run.stopped || token === undefined) return
      update()
      if (++frames >= 10) run.ready()
      else if (token !== undefined) waitForBox()
    })
  }
  if (token !== undefined) waitForBox()

  return () => {
    if (run.stopped) return
    run.stopped = true
    cancelAnimationFrame(frame)
    teardown()
    run.ready()
    styles.restore()
    attributes.restore()
    arrowStyles?.restore()
  }
}
