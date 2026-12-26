/*
 * Which of an axis's ticks to show, so their labels don't overlap: recharts' `interval`
 * (recharts/src/cartesian/getTicks.ts and getEquidistantTicks.ts), ported as is.
 *
 * recharts is MIT licensed; its notice is in NOTICE, and the build keeps it in the module that
 * ships this (see rollup.config.mjs).
 */
import { isString } from '@sindresorhus/is'
import { getStringSize, type TextStyle } from './text-size.ts'

/** One tick: its value, where it sits along the axis, and its index among the axis's ticks. */
export interface Tick {
  value: unknown
  coordinate: number
  index: number
  /** Where its label is drawn, when it is moved to stay inside the chart. */
  tickCoord?: number
  isShow?: boolean
}

/** How an axis thins its ticks: as recharts' `interval` prop. */
export type TickInterval =
  | number
  | 'preserveStart'
  | 'preserveEnd'
  | 'preserveStartEnd'
  | 'equidistantPreserveStart'
  | 'equidistantPreserveEnd'

export type Orientation = 'top' | 'bottom' | 'left' | 'right'

export interface TickIntervalOptions {
  ticks: Tick[]
  /** The area the labels must fit in: the whole chart. */
  viewBox: { x: number; y: number; width: number; height: number }
  orientation: Orientation
  interval: TickInterval
  minTickGap: number
  tickFormatter?: (value: never, index: number) => unknown
  unit?: string
  /** Whether labels are drawn at all (`tick={false}` draws none). */
  tick: boolean
  angle?: number
  style: TextStyle
}

/** The axis the labels must fit along. */
interface Axis {
  ticks: Tick[]
  /** 1 where the coordinates grow along the axis, else -1. */
  sign: number
  start: number
  end: number
  /** The least space between two labels. */
  gap: number
  sizeOf: (tick: Tick, index: number) => number
}

/** The size of a tick's label, measured the first time it is read. */
function sizeReader(axis: Axis, index: number): () => number {
  let size: number | undefined
  return () => (size ??= axis.sizeOf(axis.ticks[index]!, index))
}

/** Whether a label at `position` is between `start` and `end`. */
function isVisible(
  sign: number,
  position: number,
  getSize: () => number,
  [start, end]: readonly [number, number],
): boolean {
  if (sign * position < sign * start || sign * position > sign * end) return false
  const size = getSize()
  return (
    sign * (position - (sign * size) / 2 - start) >= 0 &&
    sign * (position + (sign * size) / 2 - end) <= 0
  )
}

function everyNth<T>(items: T[], n: number): T[] {
  if (n < 1) return []
  if (n === 1) return items
  return items.filter((_, i) => i % n === 0)
}

/** Where the label of the axis's last tick goes, moved back where it is past the axis's end. */
function endCoord({ sign, end }: Axis, { coordinate }: Tick, size: number): number {
  const overflow = sign * (coordinate + (sign * size) / 2 - end)
  return overflow > 0 ? coordinate - overflow * sign : coordinate
}

/** Where the label of the axis's first tick goes, moved on where it is before the axis's start. */
function startCoord({ sign, start }: Axis, { coordinate }: Tick, size: number): number {
  const overflow = sign * (coordinate - (sign * size) / 2 - start)
  return overflow < 0 ? coordinate - overflow * sign : coordinate
}

/** Shows the labels that fit from the axis's end back to its start. */
function ticksEnd(axis: Axis): Tick[] {
  const { ticks, sign, start, gap } = axis
  const result = ticks.slice()
  let end = axis.end
  for (let i = result.length - 1; i >= 0; i--) {
    const tick = ticks[i]!
    const size = sizeReader(axis, i)
    const isLast = i === result.length - 1
    const tickCoord = isLast ? endCoord(axis, tick, size()) : tick.coordinate
    result[i] = { ...tick, tickCoord }
    if (!isVisible(sign, tickCoord, size, [start, end])) continue
    end = tickCoord - sign * (size() / 2 + gap)
    result[i] = { ...tick, tickCoord, isShow: true }
  }
  return result
}

/** Shows the label of the last tick, and gives where the labels before it must end. */
function showTail(axis: Axis, result: Tick[]): number {
  const { ticks, sign, start, end, gap } = axis
  const last = ticks.length - 1
  const tail = ticks[last]!
  const size = axis.sizeOf(tail, last)
  const tickCoord = endCoord(axis, tail, size)
  const isShow = isVisible(sign, tickCoord, () => size, [start, end])
  result[last] = isShow ? { ...tail, tickCoord, isShow } : { ...tail, tickCoord }
  return isShow ? tickCoord - sign * (size / 2 + gap) : end
}

/** Shows the labels that fit from the axis's start, after the last tick's with `preserveEnd`. */
function ticksStart(axis: Axis, preserveEnd: boolean): Tick[] {
  const { ticks, sign, gap } = axis
  const result = ticks.slice()
  const end = preserveEnd ? showTail(axis, result) : axis.end
  const count = preserveEnd ? ticks.length - 1 : ticks.length
  let start = axis.start
  for (let i = 0; i < count; i++) {
    const tick = ticks[i]!
    const size = sizeReader(axis, i)
    const tickCoord = i === 0 ? startCoord(axis, tick, size()) : tick.coordinate
    result[i] = { ...tick, tickCoord }
    if (!isVisible(sign, tickCoord, size, [start, end])) continue
    start = tickCoord + sign * (size() / 2 + gap)
    result[i] = { ...tick, tickCoord, isShow: true }
  }
  return result
}

/** Whether the labels fit when only every `step`th tick from `first` is shown. */
function fitsEvery(axis: Axis, step: number, first: number): boolean {
  const { ticks, sign, end, gap } = axis
  let start = axis.start
  for (let index = first; index < ticks.length; index += step) {
    const { coordinate } = ticks[index]!
    const size = sizeReader(axis, index)
    if (index !== first && !isVisible(sign, coordinate, size, [start, end])) return false
    start = coordinate + sign * (size() / 2 + gap)
  }
  return true
}

/** The most ticks at equal steps whose labels fit, the first tick among them. */
function equidistant(axis: Axis): Tick[] {
  for (let step = 1; step <= axis.ticks.length; step++) {
    if (fitsEvery(axis, step, 0)) return everyNth(axis.ticks, step)
  }
  return []
}

/** The most ticks at equal steps whose labels fit, the last tick among them. */
function equidistantPreserveEnd(axis: Axis): Tick[] {
  const { length } = axis.ticks
  for (let step = 1; step <= length; step++) {
    const first = (length - 1) % step
    if (fitsEvery(axis, step, first)) return axis.ticks.filter((_, i) => i % step === first)
  }
  return []
}

/** The width a label takes along a horizontal axis once rotated by `angle` degrees. */
function angledWidth(size: { width: number; height: number }, angle = 0): number {
  if (angle % 180 === 0) return size.width
  const radians = (angle * Math.PI) / 180
  const sinAngle = Math.abs(Math.sin(radians))
  const cosAngle = Math.abs(Math.cos(radians))
  const angleThreshold = Math.atan(size.height / size.width)
  return radians > angleThreshold && radians < Math.PI - angleThreshold
    ? size.height / sinAngle
    : size.width / cosAngle
}

/** Measures a tick's label along the axis: its width (with the unit's) or its height. */
function labelSizer(options: TickIntervalOptions, isWidth: boolean): Axis['sizeOf'] {
  const { tickFormatter, unit, style, angle } = options
  const unitSize = unit && isWidth ? getStringSize(unit, style) : { width: 0, height: 0 }
  return (tick, index) => {
    const value = tickFormatter ? tickFormatter(tick.value as never, index) : tick.value
    const size = getStringSize(value, style)
    if (!isWidth) return size.height
    return angledWidth(
      { width: size.width + unitSize.width, height: size.height + unitSize.height },
      angle,
    )
  }
}

/** The axis the labels must fit along: across the chart, or down it. */
function axisOf(options: TickIntervalOptions): Axis {
  const { ticks, viewBox, orientation, minTickGap } = options
  const isWidth = orientation === 'top' || orientation === 'bottom'
  const [first, second] = ticks
  const sign = second ? Math.sign(second.coordinate - first!.coordinate) || 1 : 1
  const low = isWidth ? viewBox.x : viewBox.y
  const high = isWidth ? viewBox.x + viewBox.width : viewBox.y + viewBox.height
  const [start, end] = sign === 1 ? [low, high] : [high, low]
  return { ticks, sign, start, end, gap: minTickGap, sizeOf: labelSizer(options, isWidth) }
}

/** The ticks to draw, each with where its label goes (`tickCoord`). */
export function visibleTicks(options: TickIntervalOptions): Tick[] {
  const { ticks, interval } = options
  if (!ticks.length || !options.tick) return []
  if (!isString(interval)) return everyNth(ticks, interval + 1)
  const axis = axisOf(options)
  if (interval === 'equidistantPreserveStart') return equidistant(axis)
  if (interval === 'equidistantPreserveEnd') return equidistantPreserveEnd(axis)
  const isFromStart = interval === 'preserveStart' || interval === 'preserveStartEnd'
  const candidates = isFromStart
    ? ticksStart(axis, interval === 'preserveStartEnd')
    : ticksEnd(axis)
  return candidates.filter(tick => tick.isShow)
}
