import { isNumber } from '@sindresorhus/is'
// The layout math of a resizable group, as react-resizable-panels (v4) does it: a layout is
// one size per panel, in percent of the space the panels share, adding up to 100. Pure
// functions, so they are easy to follow and to test.

/** A size as a panel's arguments give it: a number of pixels, or a string with a unit. */
export type PanelSize = number | string

/** The units a size can be in. A string without a unit is a percentage. */
export type SizeUnit = '%' | 'px' | 'rem' | 'em' | 'vh' | 'vw'

/** One panel's constraints, in percent of the group. */
export interface PanelConstraints {
  /** Default 0. */
  minSize: number
  /** Default 100. */
  maxSize: number
  /** Whether it can collapse to `collapsedSize`. */
  collapsible: boolean
  /** Its size when collapsed. Default 0. */
  collapsedSize: number
  /** How far past `minSize` (or `collapsedSize`) it must go to collapse (or expand). */
  collapsedThreshold?: number
  /** Its first size, if it asks for one. */
  defaultSize?: number
  /** A disabled panel isn't resized, by its own handles or by another's. */
  disabled: boolean
}

/** What caused a change: it decides how collapsible panels snap. */
export type ResizeTrigger = 'keyboard' | 'pointer' | 'imperative'

/** Sizes are rounded to three decimals, as react-resizable-panels' are, so float dust is equal. */
export function round(value: number): number {
  return parseFloat(value.toFixed(3))
}

/** Whether two sizes are the same, within `tolerance` after rounding. */
export function same(a: number, b: number, tolerance = 0): boolean {
  return Math.abs(round(a) - round(b)) <= tolerance
}

/** -1, 0 or 1, comparing two sizes as `same()` does. */
export function compare(a: number, b: number): -1 | 0 | 1 {
  if (same(a, b)) return 0
  return a > b ? 1 : -1
}

/** Whether two layouts have the same sizes. */
export function sameLayout(a: readonly number[], b: readonly number[]): boolean {
  return a.length === b.length && a.every((size, index) => compare(size, b[index]!) === 0)
}

/**
 * A size argument's number and unit: a number is pixels, and a string is a percentage unless it
 * ends in `%`, `px`, `rem`, `em`, `vh` or `vw`.
 */
export function parseSize(size: PanelSize): [value: number, unit: SizeUnit] {
  if (isNumber(size)) return [size, 'px']
  const value = parseFloat(size)
  const trimmed = size.trim()
  for (const unit of ['%', 'px', 'rem', 'vh', 'vw', 'em'] as const) {
    if (trimmed.endsWith(unit)) return [value, unit]
  }
  return [value, '%']
}

/**
 * A size in pixels: a percentage of `axisSize`, or pixels, `em` (the element's font size),
 * `rem` (the root's), `vh` or `vw`.
 */
export function toPixels(size: PanelSize, axisSize: number, element: Element): number {
  const [value, unit] = parseSize(size)
  const view = element.ownerDocument.defaultView ?? window
  switch (unit) {
    case '%':
      return (value / 100) * axisSize
    case 'px':
      return value
    case 'em':
      return value * parseFloat(view.getComputedStyle(element).fontSize)
    case 'rem':
      return (
        value * parseFloat(view.getComputedStyle(element.ownerDocument.documentElement).fontSize)
      )
    case 'vh':
      return (value / 100) * view.innerHeight
    case 'vw':
      return (value / 100) * view.innerWidth
  }
}

/** A size in percent of `axisSize`, rounded. A percentage needs no `axisSize`. */
export function toPercent(size: PanelSize, axisSize: number, element: Element): number {
  const [value, unit] = parseSize(size)
  if (unit === '%') return round(value)
  if (axisSize <= 0) return 0
  return round((toPixels(size, axisSize, element) / axisSize) * 100)
}

/** Whether a size depends on the group's size: anything but a percentage. */
export function isAbsolute(size: PanelSize | undefined): boolean {
  return size !== undefined && parseSize(size)[1] !== '%'
}

/** The size for one below the minimum: the minimum, or the collapsed size past the threshold. */
function belowMinimum(
  { collapsedSize, collapsedThreshold, collapsible, minSize }: PanelConstraints,
  previous: number,
  size: number,
): number {
  if (!collapsible) return minSize
  const threshold = collapsedThreshold ?? (minSize - collapsedSize) / 2
  const wasCollapsed = compare(previous, collapsedSize) <= 0
  const boundary = wasCollapsed ? collapsedSize + threshold : minSize - threshold
  const side = compare(size, boundary)
  const collapses =
    compare(size, collapsedSize) <= 0 ||
    side < 0 ||
    (collapsedThreshold !== undefined && wasCollapsed && side === 0)
  return collapses ? collapsedSize : minSize
}

/**
 * The size a panel can take when asked for `size`: its minimum, or its collapsed size past the
 * threshold, when below the minimum, and no more than its maximum. A disabled panel keeps
 * `previous` unless `override` (an imperative resize, or validating a layout).
 */
export function constrain(
  constraints: PanelConstraints,
  previous: number,
  size: number,
  override = false,
): number {
  if (constraints.disabled && !override) return previous
  const fitted =
    compare(size, constraints.minSize) < 0 ? belowMinimum(constraints, previous, size) : size
  return round(Math.min(constraints.maxSize, fitted))
}

/**
 * The first layout: each panel's `defaultSize`, and the space left shared equally by the panels
 * that don't ask for one. Not yet validated.
 */
export function defaultLayout(constraints: readonly PanelConstraints[]): number[] {
  let asked = 0
  let total = 0
  for (const panel of constraints) {
    if (panel.defaultSize === undefined) continue
    asked += 1
    total += round(panel.defaultSize)
  }
  const share = constraints.length > asked ? round((100 - total) / (constraints.length - asked)) : 0
  return constraints.map(panel =>
    panel.defaultSize === undefined ? share : round(panel.defaultSize),
  )
}

/** The sizes scaled to add up to 100, or equal ones where they add up to nothing. */
function scaleTo100(layout: readonly number[]): number[] {
  const total = layout.reduce((sum, size) => sum + size, 0)
  if (same(total, 100)) return [...layout]
  return layout.map(size => (total > 0 ? (100 / total) * size : 100 / layout.length))
}

/** Gives what is left over (or short) to the first panels that can take it. */
function spread(
  layout: number[],
  remaining: number,
  constraints: readonly PanelConstraints[],
): void {
  for (let index = 0; index < layout.length; index++) {
    const previous = layout[index]!
    const safe = constrain(constraints[index]!, previous, previous + remaining, true)
    if (previous === safe) continue
    remaining -= safe - previous
    layout[index] = safe
    if (same(remaining, 0)) return
  }
}

/**
 * A layout every panel's constraints accept, adding up to 100: scaled to 100 first, then each
 * size constrained, and what that leaves over (or short) given to the first panels that can
 * take it.
 */
export function validateLayout(
  layout: readonly number[],
  constraints: readonly PanelConstraints[],
): number[] {
  if (layout.length !== constraints.length) {
    throw new Error(
      `Joinery: a layout of ${layout.length} sizes for ${constraints.length} resizable panels`,
    )
  }
  const next = scaleTo100(layout)
  let remaining = 0
  for (let index = 0; index < next.length; index++) {
    const unsafe = next[index]!
    const safe = constrain(constraints[index]!, layout[index]!, unsafe, true)
    if (unsafe !== safe) {
      remaining += unsafe - safe
      next[index] = safe
    }
  }
  if (!same(remaining, 0)) spread(next, remaining, constraints)
  return next
}

export interface AdjustOptions {
  /** How far to move the boundary, in percent: positive grows the panels before it. */
  delta: number
  /** The layout when the move started (the drag's first, or the current). */
  initial: readonly number[]
  /** The layout now, returned unchanged when the move can't happen. */
  previous: readonly number[]
  constraints: readonly PanelConstraints[]
  /** The panels either side of the boundary: `[before, after]`, as indices. */
  pivot: readonly [number, number]
  trigger: ResizeTrigger
}

/** A move of the boundary between the panels `before` and `after`. */
interface Move {
  initial: readonly number[]
  constraints: readonly PanelConstraints[]
  before: number
  after: number
  /** Whether a disabled panel changes size too. */
  override: boolean
}

/** `size` in the direction of `delta`. */
const towards = (delta: number, size: number): number => (delta < 0 ? -size : size)

/**
 * A key press expands a collapsed panel to its minimum, and collapses one at its minimum, in one
 * step.
 */
function keyboardDelta(move: Move, delta: number): number {
  const { initial, constraints, before, after } = move
  const [growing, shrinking] = delta < 0 ? [after, before] : [before, after]
  const opening = constraints[growing]!
  let wanted = delta
  if (opening.collapsible && same(initial[growing]!, opening.collapsedSize)) {
    wanted = atLeast(wanted, opening.minSize - initial[growing]!)
  }
  const closing = constraints[shrinking]!
  if (closing.collapsible && same(initial[shrinking]!, closing.minSize)) {
    wanted = atLeast(wanted, initial[shrinking]! - closing.collapsedSize)
  }
  return wanted
}

/** `delta`, or `size` in its direction when that is more. */
function atLeast(delta: number, size: number): number {
  return compare(size, Math.abs(delta)) > 0 ? towards(delta, size) : delta
}

/**
 * A collapsed panel that a drag (or a resize) grows opens only past its threshold, and then all
 * the way to its minimum.
 */
function openingDelta({ initial, constraints, before, after }: Move, delta: number): number {
  const index = delta < 0 ? after : before
  const { collapsible, collapsedSize, collapsedThreshold, minSize } = constraints[index]!
  const size = initial[index]!
  const staysBelow = compare(size + Math.abs(delta), minSize) < 0
  if (!collapsible || compare(size, minSize) >= 0 || !staysBelow) return delta
  const range = minSize - collapsedSize
  const side = compare(Math.abs(delta), collapsedThreshold ?? range / 2)
  const opens = side > 0 || (side === 0 && collapsedThreshold === undefined && delta < 0)
  return opens ? towards(delta, range) : 0
}

/** The most the growing side can take: no move goes further than that. */
function limitDelta(
  { initial, constraints, before, after, override }: Move,
  delta: number,
): number {
  const step = delta < 0 ? 1 : -1
  let available = 0
  for (let index = delta < 0 ? after : before; index in constraints; index += step) {
    const size = initial[index]!
    available += constrain(constraints[index]!, size, 100, override) - size
  }
  return towards(delta, Math.min(Math.abs(delta), Math.abs(available)))
}

/**
 * The shrinking side gives up the space, the panel nearest the boundary first. It writes the
 * sizes to `next`, and returns how much was given up.
 */
function shrink(move: Move, delta: number, next: number[]): number {
  const { initial, constraints, before, after, override } = move
  const step = delta < 0 ? -1 : 1
  let applied = 0
  for (let index = delta < 0 ? before : after; index in constraints; index += step) {
    const remaining = Math.abs(delta) - Math.abs(applied)
    const size = initial[index]!
    const safe = constrain(constraints[index]!, size, size - remaining, override)
    if (same(size, safe)) continue
    applied += size - safe
    next[index] = safe
    if (compare(applied, Math.abs(delta)) >= 0) break
  }
  return applied
}

/**
 * The growing side takes what was given up: the panel nearest the boundary, then, if it can't
 * take it all, the ones beyond it.
 */
function grow(move: Move, delta: number, applied: number, next: number[]): void {
  const { initial, constraints, before, after, override } = move
  const nearest = delta < 0 ? after : before
  const unsafe = initial[nearest]! + applied
  next[nearest] = constrain(constraints[nearest]!, initial[nearest]!, unsafe, override)
  if (same(next[nearest], unsafe)) return
  let remaining = unsafe - next[nearest]
  const step = delta > 0 ? -1 : 1
  for (let index = nearest; index in constraints; index += step) {
    const current = next[index]!
    const fitted = constrain(constraints[index]!, current, current + remaining, override)
    if (!same(current, fitted)) {
      remaining -= fitted - current
      next[index] = fitted
    }
    if (same(remaining, 0)) return
  }
}

/**
 * Moves the boundary between two panels by `delta` percent, as react-resizable-panels'
 * `adjustLayoutByDelta` does: the panel on the growing side grows, and the panels on the
 * shrinking side give up the space, the nearest first, each down to its minimum (or collapsed,
 * past its threshold). Constraints bound the move on both sides, so a drag past a limit stops
 * there. Returns `previous` when nothing can change.
 */
export function adjustLayout({
  delta,
  initial,
  previous,
  constraints,
  pivot: [before, after],
  trigger,
}: AdjustOptions): readonly number[] {
  if (same(delta, 0)) return initial
  const move: Move = { initial, constraints, before, after, override: trigger === 'imperative' }
  const wanted = trigger === 'keyboard' ? keyboardDelta(move, delta) : openingDelta(move, delta)
  const limited = limitDelta(move, wanted)
  const next = [...initial]
  const applied = shrink(move, limited, next)
  if (sameLayout(previous, next)) return previous
  grow(move, limited, applied, next)
  const total = next.reduce((sum, size) => sum + size, 0)
  return same(total, 100, 0.1) ? next : previous
}

/**
 * The ARIA values of the handle after panel `index`: the panel's size now, and the smallest
 * and largest it can reach by moving that handle (collapsed, or its minimum, to its maximum),
 * given its neighbours' constraints.
 */
export function handleRange(
  layout: readonly number[],
  constraints: readonly PanelConstraints[],
  index: number,
): { now: number; min: number; max: number } {
  const panel = constraints[index]!
  const now = layout[index]!
  const pivot = [index, index + 1] as const
  const reach = (target: number) =>
    validateLayout(
      adjustLayout({
        delta: target - now,
        initial: layout,
        previous: layout,
        constraints,
        pivot,
        trigger: 'pointer',
      }),
      constraints,
    )[index]!
  return {
    now,
    min: reach(panel.collapsible ? panel.collapsedSize : panel.minSize),
    max: reach(panel.maxSize),
  }
}

/**
 * A layout for panels of which some are new (no size). Panels that were there keep their size;
 * new ones take theirs, or share what is left, or, with nothing left, take an equal share as the
 * others make room (as a new window opens in a tiling window manager). Not yet validated.
 */
export function layoutWithNew(
  sizes: ReadonlyArray<number | undefined>,
  constraints: readonly PanelConstraints[],
): number[] {
  const known = sizes.map((size, index) => size ?? constraints[index]!.defaultSize)
  const unasked = known.filter(size => size === undefined).length
  const taken =
    sizes.reduce<number>((sum, size) => sum + (size ?? 0), 0) +
    sizes.reduce<number>(
      (sum, size, index) =>
        size === undefined ? sum + (constraints[index]!.defaultSize ?? 0) : sum,
      0,
    )
  const left = unasked ? (100 - taken) / unasked : 0
  const share = unasked && left < 1 ? 100 / sizes.length : left
  return known.map(size => size ?? share)
}

/**
 * A layout after its group went from `previousAxis` to `axis` pixels: the panels of which `fixed`
 * is true keep their size in pixels, and the others share the rest as before. Not yet validated.
 */
export function layoutKeepingPixels(
  layout: readonly number[],
  fixed: readonly boolean[],
  previousAxis: number,
  axis: number,
): number[] {
  const kept = layout.map((size, index) =>
    fixed[index] ? (size / 100) * (previousAxis / axis) * 100 : size,
  )
  const totalOf = (isFixed: boolean) =>
    kept.reduce((sum, size, index) => (fixed[index] === isFixed ? sum + size : sum), 0)
  const relative = totalOf(false)
  const scale = relative > 0 ? Math.max(0, 100 - totalOf(true)) / relative : 0
  return kept.map((size, index) => (fixed[index] ? size : size * scale))
}
