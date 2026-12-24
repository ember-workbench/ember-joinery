/*
 * What the cartesian and the radial bar charts share: how series stack, and where the bars of a
 * band go (recharts' `getStackedData` and `getBarPositions`).
 *
 * recharts is MIT licensed; its notice is in NOTICE, and the build keeps it in the module that
 * ships this (see rollup.config.mjs).
 */
import {
  stack as d3Stack,
  stackOffsetExpand,
  stackOffsetNone,
  stackOffsetSilhouette,
  stackOffsetWiggle,
  stackOrderNone,
} from 'd3-shape'

/** How stacked series stack, as recharts' `stackOffset`. */
export type StackOffset = 'none' | 'expand' | 'sign' | 'positive' | 'silhouette' | 'wiggle'

/** recharts' `sign` offset: positives stack up from 0, negatives down. */
function offsetSign(series: number[][][], order: Iterable<number>): void {
  stackByRow(series, order, (value, tops) => {
    const side = value >= 0 ? 'positive' : 'negative'
    const from = tops[side]
    tops[side] = from + value
    return [from, tops[side]]
  })
}

/** recharts' `positive` offset: only positives stack; negatives count as 0. */
function offsetPositive(series: number[][][], order: Iterable<number>): void {
  stackByRow(series, order, (value, tops) => {
    if (!(value >= 0)) return [0, 0]
    const from = tops.positive
    tops.positive = from + value
    return [from, tops.positive]
  })
}

/** Lays each row's values out, a series after the other, with `place`. */
function stackByRow(
  series: number[][][],
  order: Iterable<number>,
  place: (value: number, tops: { positive: number; negative: number }) => [number, number],
): void {
  const n = series[0]?.length ?? 0
  for (let j = 0; j < n; ++j) {
    const tops = { positive: 0, negative: 0 }
    for (const i of order) {
      const point = series[i]![j]!
      const value = Number.isNaN(point[1]!) ? point[0]! : point[1]!
      const [from, to] = place(value, tops)
      point[0] = from
      point[1] = to
    }
  }
}

const OFFSETS = {
  none: stackOffsetNone,
  expand: stackOffsetExpand,
  silhouette: stackOffsetSilhouette,
  wiggle: stackOffsetWiggle,
  sign: offsetSign,
  positive: offsetPositive,
}

/** A series that can stack: series with the same key stack on each other. */
interface Stackable {
  id: string
  stackId?: string | number | null
}

/** Whether a series is in a stack. */
export const isStacked = (series: Stackable): boolean =>
  series.stackId !== undefined && series.stackId !== null

/** The stacked series, a list for each key, in the order of their first series. */
export function groupStacks<S extends Stackable>(
  series: readonly S[],
  keyOf: (series: S) => string,
): Map<string, S[]> {
  const groups = new Map<string, S[]>()
  for (const each of series) {
    if (!isStacked(each)) continue
    const members = groups.get(keyOf(each))
    if (members) members.push(each)
    else groups.set(keyOf(each), [each])
  }
  return groups
}

/** Each stacked series' `[bottom, top]` per row, by series id. */
export function stackRows<S extends Stackable>(
  groups: Map<string, S[]>,
  data: readonly unknown[],
  offset: StackOffset,
  valueOf: (row: unknown, series: S) => number,
): Map<string, [number, number][]> {
  const result = new Map<string, [number, number][]>()
  for (const members of groups.values()) {
    const stacked = d3Stack<unknown, number>()
      .keys(members.map((_, i) => i))
      .value((row, i) => valueOf(row, members[i]!))
      .order(stackOrderNone)
      .offset(OFFSETS[offset] as never)(data as unknown[])
    stacked.forEach((layer, i) => {
      result.set(
        members[i]!.id,
        layer.map(point => [point[0], point[1]]),
      )
    })
  }
  return result
}

/** The bars of a band: its size, a slot per bar or stack, and the space between them. */
export interface BarBand {
  bandSize: number
  slots: readonly { barSize?: number }[]
  /** The space between two slots, in pixels. */
  gap: number
  /** The space at each end of the band, in pixels. */
  categoryGap: number
  maxBarSize?: number
}

/** Where a slot goes in its band, and its size. */
export interface BarPosition {
  offset: number
  size: number
}

/** recharts' `getBarPositions`: each slot's offset in the band and its size. */
export function barPositions(band: BarBand): BarPosition[] {
  const [first] = band.slots
  if (!first) return []
  return Number.isFinite(first.barSize) ? givenSizes(band) : equalSizes(band)
}

/** The slots at the sizes they were given, shrunk to nine tenths of the band where they fill it. */
function givenSizes({ bandSize, slots, gap }: BarBand): BarPosition[] {
  const len = slots.length
  const sizes = slots.reduce((total, slot) => total + (slot.barSize ?? 0), 0)
  let realGap = gap
  let sum = sizes + (len - 1) * gap
  if (sum >= bandSize) {
    sum -= (len - 1) * gap
    realGap = 0
  }
  let fullBarSize: number | undefined
  if (sum >= bandSize && bandSize / len > 0) {
    fullBarSize = (bandSize / len) * 0.9
    sum = len * fullBarSize
  }
  const start = ((bandSize - sum) / 2) >> 0
  let previous = { offset: start - realGap, size: 0 }
  return slots.map(slot => {
    const position = {
      offset: previous.offset + previous.size + realGap,
      size: fullBarSize ?? slot.barSize ?? 0,
    }
    previous = position
    return position
  })
}

/** The slots at an equal share of the band. */
function equalSizes({ bandSize, slots, gap, categoryGap, maxBarSize }: BarBand): BarPosition[] {
  const len = slots.length
  const room = bandSize - 2 * categoryGap
  const realGap = room - (len - 1) * gap <= 0 ? 0 : gap
  let originalSize = (room - (len - 1) * realGap) / len
  if (originalSize > 1) originalSize >>= 0
  const size = Number.isFinite(maxBarSize) ? Math.min(originalSize, maxBarSize!) : originalSize
  return slots.map((_, i) => ({
    offset: categoryGap + (originalSize + realGap) * i + (originalSize - size) / 2,
    size,
  }))
}
