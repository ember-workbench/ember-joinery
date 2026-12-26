/*
 * The geometry of a cartesian chart (area, bar and line charts), computed the way recharts 3
 * computes it, so a Joinery chart draws the same marks in the same places: the plot area left
 * by the margins, axes and legend; each axis's domain, scale and ticks; the grid's lines; and
 * each series' points, stacked where they share a `stackId`.
 *
 * Everything here is a pure function of the chart's settings and size, except text
 * measurement (./text-size.ts), which the axes use to drop overlapping ticks.
 *
 * recharts is MIT licensed; its notice is in NOTICE, and the build keeps it in the module that
 * ships this (see rollup.config.mjs).
 */
import { isFunction, isString, isUndefined } from '@sindresorhus/is'
import { scaleBand, scaleLinear, scalePoint } from 'd3-scale'
import { getNiceTickValues, getTickValuesFixedDomain } from './nice-ticks.ts'
import { visibleTicks, type Orientation, type Tick, type TickInterval } from './tick-interval.ts'
import type { TextStyle } from './text-size.ts'
import {
  barPositions,
  groupStacks,
  isStacked,
  stackRows,
  type BarPosition,
  type StackOffset,
} from './stacking.ts'

export type { StackOffset }

/** One row of a chart's `@data`. */
export type Datum = Record<string, unknown>

/** Where a value comes from in a row: a key, or a function of the row. */
export type DataKey = string | number | ((datum: Datum) => unknown)

/** The value at `dataKey` in a row. */
export function valueOf(datum: unknown, dataKey: DataKey | undefined, fallback?: unknown): unknown {
  if (dataKey === undefined || datum === null || datum === undefined) return fallback
  if (isFunction(dataKey)) return dataKey(datum as Datum)
  return (datum as Datum)[dataKey] ?? fallback
}

/** The space around the plot area, in pixels. */
export interface Margin {
  top?: number
  right?: number
  bottom?: number
  left?: number
}

export interface Box {
  top: number
  right: number
  bottom: number
  left: number
  width: number
  height: number
}

export type Layout = 'horizontal' | 'vertical'
export type ChartName = 'AreaChart' | 'BarChart' | 'LineChart' | 'ComposedChart'

/** A domain bound: a number, `auto`, `dataMin`/`dataMax`, `dataMin - 10`, or a function. */
export type DomainBound = number | string | ((value: number) => number)

/** What an axis does, with recharts' defaults filled in. */
export interface AxisSettings {
  axis: 'x' | 'y'
  /** Whether the chart has this axis as an element (`XAxis`/`YAxis`) or made it up. */
  implicit: boolean
  dataKey?: DataKey
  type: 'category' | 'number'
  hide: boolean
  /** An x-axis's height; a y-axis's is the plot's. */
  height: number
  /** A y-axis's width; an x-axis's is the plot's. */
  width: number
  orientation: Orientation
  mirror: boolean
  reversed: boolean
  padding: { start: number; end: number }
  domain?: readonly [DomainBound, DomainBound]
  allowDataOverflow: boolean
  allowDecimals: boolean
  tickCount: number
  ticks?: readonly unknown[]
  tick: boolean
  tickLine: boolean
  axisLine: boolean
  tickSize: number
  tickMargin: number
  minTickGap: number
  interval: TickInterval
  tickFormatter?: (value: never, index: number) => unknown
  unit?: string
  angle: number
  stroke: string
  scale: 'auto' | 'linear' | 'band' | 'point'
}

export const DEFAULT_Y_AXIS_WIDTH = 60
export const DEFAULT_X_AXIS_HEIGHT = 30

/** recharts' defaults for an axis, before an `XAxis` or `YAxis` overrides them. */
export function defaultAxis(axis: 'x' | 'y', implicit: boolean): AxisSettings {
  return {
    axis,
    implicit,
    type: axis === 'x' ? 'category' : 'number',
    hide: implicit,
    height: DEFAULT_X_AXIS_HEIGHT,
    width: DEFAULT_Y_AXIS_WIDTH,
    orientation: axis === 'x' ? 'bottom' : 'left',
    mirror: false,
    reversed: false,
    padding: { start: 0, end: 0 },
    allowDataOverflow: false,
    allowDecimals: true,
    tickCount: 5,
    tick: true,
    tickLine: true,
    axisLine: true,
    tickSize: 6,
    tickMargin: 2,
    minTickGap: 5,
    interval: 'preserveEnd',
    angle: 0,
    stroke: '#666',
    scale: 'auto',
  }
}

export type SeriesType = 'area' | 'bar' | 'line'

/** A series as the chart reads it: its kind, where its values come from, and its stack. */
export interface SeriesSettings {
  id: string
  type: SeriesType
  dataKey: DataKey
  name?: string
  stackId?: string | number
  hide: boolean
  /** An area's base: a number, or `dataMin`/`dataMax`. Default: the axis's base. */
  baseValue?: number | 'dataMin' | 'dataMax'
  barSize?: number
  maxBarSize?: number
  /** Whether a bar draws with its own `@shape`, which may draw something where a bar is empty. */
  hasCustomShape?: boolean
}

/** A point of a series, with the value it shows and the row it came from. */
export interface SeriesPoint {
  x: number | null
  y: number | null
  value: unknown
  payload: unknown
  index: number
}

/** A bar: its rectangle and the value it shows. */
export interface BarRectangle {
  x: number
  y: number
  width: number
  height: number
  value: unknown
  payload: unknown
  index: number
  /** The x (or y, in a vertical chart) of the bar's band, for the tooltip's cursor. */
  background: { x: number; y: number; width: number; height: number }
}

export interface SeriesGeometry {
  settings: SeriesSettings
  points: SeriesPoint[]
  /** An area's base: a pixel line, or the stacked series' points below it. */
  base: number | SeriesPoint[]
  bars: BarRectangle[]
}

/** A tick an axis draws: its line, its label's position, and its text. */
export interface AxisTick {
  value: unknown
  index: number
  coordinate: number
  line: { x1: number; y1: number; x2: number; y2: number }
  label: { x: number; y: number }
  text: string
}

export interface AxisGeometry {
  settings: AxisSettings
  /** The axis's own box: beside the plot area for an axis that is drawn. */
  box: { x: number; y: number; width: number; height: number }
  line: { x1: number; y1: number; x2: number; y2: number }
  ticks: AxisTick[]
  textAnchor: 'start' | 'middle' | 'end'
  /** The first line's `dy`, which sets the label's baseline against its anchor point. */
  dy: string
}

export interface CartesianInput {
  chartName: ChartName
  layout: Layout
  width: number
  height: number
  margin: Required<Margin>
  data: readonly unknown[]
  xAxis: AxisSettings
  yAxis: AxisSettings
  series: readonly SeriesSettings[]
  stackOffset: StackOffset
  barCategoryGap: number | string
  barGap: number | string
  barSize?: number
  maxBarSize?: number
  /** The legend's measured box and where it sits, when the chart has one. */
  legend?: {
    width: number
    height: number
    verticalAlign: 'top' | 'middle' | 'bottom'
    align: 'left' | 'center' | 'right'
    layout: Layout
  }
  /** The tick labels' font, read from the rendered labels (as recharts reads it). */
  tickStyle: { x: TextStyle; y: TextStyle }
  /** Whether to drop overlapping ticks by measuring their labels; off in a server render. */
  measure: boolean
}

export interface CartesianGeometry {
  offset: Box
  xAxis: AxisGeometry
  yAxis: AxisGeometry
  /** The category axis's ticks, one per row, as the tooltip finds the row under the pointer. */
  categoryTicks: { index: number; coordinate: number; value: unknown }[]
  bandSize: number
  grid: { horizontal: number[]; vertical: number[] }
  series: SeriesGeometry[]
  /** The value axis's domain, after stacking and nice ticks. */
  valueDomain: [number, number]
}

/** A percentage of `total` (`'10%'`), or a number as is. */
export function percentValue(
  value: number | string | undefined,
  total: number,
  fallback = 0,
): number {
  if (value === undefined || value === null) return fallback
  if (!isString(value)) return value
  const trimmed = value.trim()
  if (trimmed.endsWith('%')) {
    const ratio = parseFloat(trimmed) / 100
    return Number.isFinite(ratio) ? total * ratio : fallback
  }
  const number = parseFloat(trimmed)
  return Number.isFinite(number) ? number : fallback
}

function isNumber(value: unknown): value is number {
  return Number.isFinite(value)
}

type Side = 'top' | 'right' | 'bottom' | 'left'

/** The room an axis takes on a side of the plot area. */
const axisRoom = (axis: AxisSettings, side: Side, size: number): number =>
  !axis.hide && !axis.mirror && axis.orientation === side ? size : 0

/** The side a legend takes room on, or none for a legend over the plot area. */
function legendSide(legend: NonNullable<CartesianInput['legend']>): Side | null {
  const { align, verticalAlign, layout } = legend
  const isBeside = layout === 'vertical' || verticalAlign === 'middle'
  if (isBeside && align !== 'center') return align
  return verticalAlign === 'middle' ? null : verticalAlign
}

/** recharts' plot area: the chart less its margins, its drawn axes and its legend. */
export function plotArea(
  input: Pick<CartesianInput, 'width' | 'height' | 'margin' | 'xAxis' | 'yAxis' | 'legend'>,
): Box {
  const { margin, xAxis, yAxis, legend } = input
  const offset = {
    top: margin.top + axisRoom(xAxis, 'top', xAxis.height),
    bottom: margin.bottom + axisRoom(xAxis, 'bottom', xAxis.height),
    left: margin.left + axisRoom(yAxis, 'left', yAxis.width),
    right: margin.right + axisRoom(yAxis, 'right', yAxis.width),
  }
  const side = legend && legendSide(legend)
  if (side) offset[side] += side === 'left' || side === 'right' ? legend.width : legend.height
  return {
    ...offset,
    width: Math.max(input.width - offset.left - offset.right, 0),
    height: Math.max(input.height - offset.top - offset.bottom, 0),
  }
}

/** Which axis lays out the categories: x, unless the chart is vertical. */
function categoryAxisOf(layout: Layout): 'x' | 'y' {
  return layout === 'horizontal' ? 'x' : 'y'
}

/** recharts' `combineRealScaleType`: a line or area chart puts categories on points, bars in bands. */
function scaleTypeOf(
  axis: AxisSettings,
  chartName: ChartName,
  hasBar: boolean,
): 'point' | 'band' | 'linear' {
  if (axis.scale !== 'auto') return axis.scale
  if (axis.type === 'category') {
    if (
      chartName === 'LineChart' ||
      chartName === 'AreaChart' ||
      (chartName === 'ComposedChart' && !hasBar)
    ) {
      return 'point'
    }
    return 'band'
  }
  return 'linear'
}

/** The pixel range an axis maps to, before `reversed`. */
function rangeOf(axis: AxisSettings, offset: Box, layout: Layout): [number, number] {
  if (axis.axis === 'x') {
    return [offset.left + axis.padding.start, offset.left + offset.width - axis.padding.end]
  }
  // A y-axis runs bottom to top, but categories in a vertical chart run top to bottom.
  if (layout === 'horizontal' || axis.type === 'number') {
    return [offset.top + offset.height - axis.padding.end, offset.top + axis.padding.start]
  }
  return [offset.top + axis.padding.start, offset.top + offset.height - axis.padding.end]
}

/** A number for each value: 0 where it is none. */
function stackValue(value: unknown): number {
  const number = Number(value)
  return Number.isFinite(number) ? number : 0
}

/** Each stacked series' `[bottom, top]` per row, by series id. */
function stackGroups(input: CartesianInput): Map<string, [number, number][]> {
  // Bars and areas stack separately, as recharts keeps one group per kind and stack id.
  const groups = groupStacks(
    input.series.filter(series => !series.hide),
    series => `${series.type}:${series.stackId}`,
  )
  return stackRows(groups, input.data, input.stackOffset, (datum, series) =>
    stackValue(valueOf(datum, series.dataKey)),
  )
}

/** A domain bound the chart resolves from the data: `auto`, `dataMin - 5`, a function. */
function resolveBound(
  bound: DomainBound,
  data: [number, number],
  which: 0 | 1,
): number | undefined {
  if (isNumber(bound)) return bound
  if (isFunction(bound)) return bound(data[which])
  if (bound === 'auto') return data[which]
  const match = /^data(Min|Max)\s*([+-])?\s*(\d+(?:\.\d+)?)?$/.exec(String(bound))
  if (!match) return undefined
  const base = match[1] === 'Min' ? data[0] : data[1]
  const delta = Number(match[3] ?? 0)
  return match[2] === '-' ? base - delta : base + delta
}

/** The numbers a row gives a series: its value, or each end of a range value. */
function numbersOf(raw: unknown): number[] {
  const values: unknown[] = Array.isArray(raw) ? raw : [raw]
  return values
    .filter(value => value !== null && value !== undefined && value !== '')
    .map(Number)
    .filter(Number.isFinite)
}

/** The least and the greatest number the shown series draw, `[0, 0]` for none. */
function dataExtent(
  input: CartesianInput,
  stacks: Map<string, [number, number][]>,
): [number, number] {
  let min = Infinity
  let max = -Infinity
  const extend = (numbers: readonly number[]) => {
    for (const number of numbers) {
      min = Math.min(min, number)
      max = Math.max(max, number)
    }
  }
  for (const series of input.series) {
    if (series.hide) continue
    const stacked = stacks.get(series.id)
    if (stacked) stacked.forEach(extend)
    else for (const datum of input.data) extend(numbersOf(valueOf(datum, series.dataKey)))
  }
  return Number.isFinite(min) ? [min, max] : [0, 0]
}

/** The nice ticks of the value axis, or none where the caller gives its ticks. */
function valueTicks(
  axis: AxisSettings,
  definition: readonly [DomainBound, DomainBound],
  domain: [number, number],
): number[] | undefined {
  if (axis.ticks) return undefined
  const ticksOf = definition.includes('auto') ? getNiceTickValues : getTickValuesFixedDomain
  return ticksOf(domain, axis.tickCount, axis.allowDecimals)
}

/** The value axis's domain: the data's (stacked) extent, the user's `domain`, and nice ticks. */
function valueDomain(
  input: CartesianInput,
  axis: AxisSettings,
  stacks: Map<string, [number, number][]>,
): { domain: [number, number]; niceTicks?: number[] } {
  if (input.stackOffset === 'expand' && stacks.size) {
    const ticks = getNiceTickValues([0, 1], axis.tickCount, axis.allowDecimals)
    return { domain: [0, 1], niceTicks: ticks }
  }
  const definition = axis.domain ?? ([0, 'auto'] as const)
  const data = dataExtent(input, stacks)
  let lower = resolveBound(definition[0], data, 0) ?? data[0]
  let upper = resolveBound(definition[1], data, 1) ?? data[1]
  if (!axis.allowDataOverflow) {
    lower = Math.min(lower, data[0])
    upper = Math.max(upper, data[1])
  }
  const niceTicks = valueTicks(axis, definition, [lower, upper])
  if (niceTicks?.length) {
    lower = Math.min(lower, niceTicks[0]!)
    upper = Math.max(upper, niceTicks[niceTicks.length - 1]!)
  }
  return { domain: [lower, upper], niceTicks }
}

/** recharts' `getBaseValue`: where an area or bar starts on the value axis. */
function baseValueOf(domain: [number, number], baseValue: SeriesSettings['baseValue']): number {
  const [a, b] = domain
  const domainMax = Math.max(a, b)
  const domainMin = Math.min(a, b)
  if (isNumber(baseValue)) return baseValue
  if (baseValue === 'dataMin') return domainMin
  if (baseValue === 'dataMax') return domainMax
  return domainMax < 0 ? domainMax : Math.max(domainMin, 0)
}

function formatTick(axis: AxisSettings, value: unknown, index: number): string {
  const formatted = axis.tickFormatter ? axis.tickFormatter(value as never, index) : value
  return `${formatted ?? ''}${axis.unit ?? ''}`
}

const isAcross = (axis: AxisSettings): boolean =>
  axis.orientation === 'top' || axis.orientation === 'bottom'

/**
 * Whether an axis's line is at the far edge of its box: the edge that touches the plot area, of
 * an axis at the top or the left, or the other one where the axis is mirrored.
 */
const isAtFarEdge = (axis: AxisSettings): boolean =>
  (axis.orientation === 'top' || axis.orientation === 'left') !== Boolean(axis.mirror)

/** recharts' `getTickLineCoord`: a tick's line and where its label is anchored. */
function tickGeometry(
  tick: Tick,
  box: AxisGeometry['box'],
  axis: AxisSettings,
): Pick<AxisTick, 'line' | 'label'> {
  const at = tick.coordinate
  const labelAt = isNumber(tick.tickCoord) ? tick.tickCoord : at
  // The tick's line runs from the axis's line, away from the plot area; its label is past it.
  const away = isAtFarEdge(axis) ? -1 : 1
  const edge = Number(isAtFarEdge(axis))
  if (isAcross(axis)) {
    const y2 = box.y + edge * box.height
    const y1 = y2 + away * axis.tickSize
    return {
      line: { x1: at, y1, x2: at, y2 },
      label: { x: labelAt, y: y1 + away * axis.tickMargin },
    }
  }
  const x2 = box.x + edge * box.width
  const x1 = x2 + away * axis.tickSize
  return {
    line: { x1, y1: at, x2, y2: at },
    label: { x: x1 + away * axis.tickMargin, y: labelAt },
  }
}

function axisLineOf(axis: AxisSettings, box: AxisGeometry['box']): AxisGeometry['line'] {
  const { x, y, width, height } = box
  const edge = Number(isAtFarEdge(axis))
  if (isAcross(axis)) {
    return { x1: x, y1: y + edge * height, x2: x + width, y2: y + edge * height }
  }
  return { x1: x + edge * width, y1: y, x2: x + edge * width, y2: y + height }
}

/** Where an axis's box starts: outside the plot area at one of its ends, or mirrored, inside. */
function boxStart(axis: AxisSettings, size: number, start: number, length: number): number {
  const isAtStart = axis.orientation === 'top' || axis.orientation === 'left'
  if (isAtStart) return axis.mirror ? start : start - size
  return axis.mirror ? start + length - size : start + length
}

/** An axis's box, beside the plot area on its side. */
function axisBox(axis: AxisSettings, offset: Box): AxisGeometry['box'] {
  const { top, left, width, height } = offset
  if (axis.axis === 'x') {
    const y = boxStart(axis, axis.height, top, height)
    return { x: left, y, width, height: axis.height }
  }
  const x = boxStart(axis, axis.width, left, width)
  return { x, y: top, width: axis.width, height }
}

/** Which end of a label is at its tick: labels run away from the plot area, or along the axis. */
function textAnchorOf(axis: AxisSettings): AxisGeometry['textAnchor'] {
  if (isAcross(axis)) return 'middle'
  return isAtFarEdge(axis) ? 'end' : 'start'
}

/** The `dy` that sets a label's baseline against its tick. */
function textDyOf(axis: AxisSettings): string {
  if (!isAcross(axis)) return '0.355em'
  return isAtFarEdge(axis) ? '0em' : '0.71em'
}

/** The ticks of an axis whose labels fit, their labels in the font of `style`. */
function shownTicks(
  input: CartesianInput,
  axis: AxisSettings,
  ticks: Tick[],
  style: TextStyle,
): Tick[] {
  const { orientation, interval, minTickGap, tickFormatter, unit, tick, angle } = axis
  return visibleTicks({
    ticks,
    viewBox: { x: 0, y: 0, width: input.width, height: input.height },
    orientation,
    interval,
    minTickGap,
    tickFormatter,
    unit,
    tick,
    angle,
    style,
  })
}

function axisGeometry(
  input: CartesianInput,
  offset: Box,
  axis: AxisSettings,
  rawTicks: Tick[],
): AxisGeometry {
  const box = axisBox(axis, offset)
  const { interval } = axis
  const shown = input.measure
    ? shownTicks(input, axis, rawTicks, input.tickStyle[axis.axis])
    : rawTicks.filter((_, i) => isString(interval) || i % (interval + 1) === 0)
  return {
    settings: axis,
    box,
    line: axisLineOf(axis, box),
    ticks: shown.map(tick => ({
      value: tick.value,
      index: tick.index,
      coordinate: tick.coordinate,
      ...tickGeometry(tick, box, axis),
      text: formatTick(axis, tick.value, tick.index),
    })),
    textAnchor: textAnchorOf(axis),
    dy: textDyOf(axis),
  }
}

// ---------------------------------------------------------------------------------------------
// The category axis

/** The category axis, laid out: where each row is, and the space it has. */
interface CategoryLayout {
  values: unknown[]
  bandSize: number
  /** From a row's place on the scale to the middle of its band. */
  middle: number
  /** Where the scale puts a row, or null for a row with no place. */
  position: (index: number) => number | null
}

function axisRange(axis: AxisSettings, offset: Box, layout: Layout): [number, number] {
  const [start, end] = rangeOf(axis, offset, layout)
  return axis.reversed ? [end, start] : [start, end]
}

/** One slot per row, or the axis's own numbers for `type="number"`. */
function categoryLayout(
  input: CartesianInput,
  axis: AxisSettings,
  range: [number, number],
): CategoryLayout {
  const hasBar = input.series.some(series => series.type === 'bar' && !series.hide)
  const values = input.data.map((datum, index) =>
    axis.dataKey === undefined ? index : valueOf(datum, axis.dataKey),
  )
  const scaleType = scaleTypeOf(axis, input.chartName, hasBar)
  if (scaleType === 'linear') {
    return { values, bandSize: 0, middle: 0, position: numberPosition(values, range) }
  }
  const scale = (scaleType === 'band' ? scaleBand<number>() : scalePoint<number>())
    .domain(values.map((_, index) => index))
    .range(range)
  const bandSize = scale.bandwidth()
  return {
    values,
    bandSize,
    middle: scaleType === 'band' ? bandSize / 2 : 0,
    position: index => scale(index) ?? null,
  }
}

/** Where a number axis puts each row's own number. */
function numberPosition(
  values: readonly unknown[],
  range: [number, number],
): CategoryLayout['position'] {
  const numbers = values.map(Number).filter(Number.isFinite)
  const extent: [number, number] = numbers.length
    ? [Math.min(...numbers), Math.max(...numbers)]
    : [0, 0]
  const scale = scaleLinear().domain(extent).range(range)
  return index => {
    const value = Number(values[index])
    return Number.isFinite(value) ? scale(value) : null
  }
}

/** The category axis's ticks: every row's, or the caller's where a row has that value. */
function categoryAxisTicks(
  axis: AxisSettings,
  { values, position, middle }: CategoryLayout,
  rowTicks: readonly Tick[],
): Tick[] {
  const ticks = axis.ticks
    ? axis.ticks.map((value, index) => ({
        index,
        value,
        coordinate: (position(values.indexOf(value)) ?? NaN) + middle,
      }))
    : rowTicks.map(tick => ({ ...tick }))
  return ticks.filter(tick => Number.isFinite(tick.coordinate))
}

// ---------------------------------------------------------------------------------------------
// The series

/** What every series of a chart is laid out with. */
interface SeriesLayout {
  input: CartesianInput
  offset: Box
  category: CategoryLayout
  /** Where the value axis puts a number, and the domain it covers. */
  valueScale: (value: number) => number
  domain: [number, number]
  stacks: Map<string, [number, number][]>
  slots: { key: string; barSize?: number }[]
}

const slotKey = (series: SeriesSettings): string =>
  isStacked(series) ? `stack:${series.stackId}` : `bar:${series.id}`

/** One slot per stack of bars, and one per bar outside a stack. */
function barSlots(input: CartesianInput): SeriesLayout['slots'] {
  const slots: SeriesLayout['slots'] = []
  for (const bar of input.series) {
    if (bar.type !== 'bar' || bar.hide) continue
    const key = slotKey(bar)
    if (slots.some(slot => slot.key === key)) continue
    slots.push({ key, barSize: bar.barSize ?? input.barSize })
  }
  return slots
}

/** Where a bar series goes in each band, or undefined for a hidden one. */
function barPositionOf(layout: SeriesLayout, settings: SeriesSettings): BarPosition | undefined {
  if (settings.hide) return undefined
  const { input, slots } = layout
  const { bandSize } = layout.category
  return barPositions({
    bandSize,
    slots,
    gap: percentValue(input.barGap, bandSize),
    categoryGap: percentValue(input.barCategoryGap, bandSize),
    maxBarSize: settings.maxBarSize ?? input.maxBarSize,
  })[slots.findIndex(slot => slot.key === slotKey(settings))]
}

/** A bar's two ends on the value axis: a stacked bar's, a range value's, or from the base. */
function barEnds(
  raw: unknown,
  base: number,
  stacked: [number, number] | undefined,
): [low: number, high: number] {
  if (stacked) return stacked
  return Array.isArray(raw) ? [Number(raw[0]), Number(raw[1])] : [base, Number(raw)]
}

/** One bar to draw: its row, and where it starts and ends, across its band and along its value. */
interface BarItem {
  payload: unknown
  value: unknown
  index: number
  bandStart: number
  size: number
  valueStart: number
  valueEnd: number
}

/** A bar's rectangle, with its band's for the tooltip's cursor. */
function barRectangle(layout: Layout, offset: Box, bar: BarItem): BarRectangle {
  const { payload, value, index, bandStart, size, valueStart, valueEnd } = bar
  if (layout === 'horizontal') {
    return {
      x: bandStart,
      y: valueEnd,
      width: size,
      height: valueStart - valueEnd,
      value,
      payload,
      index,
      background: { x: bandStart, y: offset.top, width: size, height: offset.height },
    }
  }
  return {
    x: valueStart,
    y: bandStart,
    width: valueEnd - valueStart,
    height: size,
    value,
    payload,
    index,
    background: { x: offset.left, y: bandStart, width: offset.width, height: size },
  }
}

function barSeries(layout: SeriesLayout, settings: SeriesSettings): SeriesGeometry {
  const { input, valueScale } = layout
  const seriesBase = baseValueOf(layout.domain, settings.baseValue)
  const stacked = layout.stacks.get(settings.id)
  const position = barPositionOf(layout, settings)
  const base = valueScale(seriesBase)
  if (!position) return { settings, points: [], base, bars: [] }
  const { size } = position
  const bars = input.data.flatMap((payload, index): BarRectangle[] => {
    const start = layout.category.position(index)
    if (start === null) return []
    const value = valueOf(payload, settings.dataKey)
    const [low, high] = barEnds(value, seriesBase, stacked?.[index])
    if (!Number.isFinite(high) || !Number.isFinite(low)) return []
    const valueStart = valueScale(low)
    const valueEnd = valueScale(high)
    // recharts leaves out a bar with no length (a zero), unless it has a shape of its own.
    if ((valueStart === valueEnd || size === 0) && !settings.hasCustomShape) return []
    const bandStart = start + position.offset
    const bar: BarItem = { payload, value, index, bandStart, size, valueStart, valueEnd }
    return [barRectangle(input.layout, layout.offset, bar)]
  })
  return { settings, points: [], base, bars }
}

/** The pixel of a point's value: the top of a stacked or range value, or null for a gap. */
function pointTop(
  raw: unknown,
  stacked: [number, number] | undefined,
  valueScale: SeriesLayout['valueScale'],
): number | null {
  if (stacked) return raw === null || raw === undefined ? null : valueScale(stacked[1])
  const value: unknown = Array.isArray(raw) ? raw[1] : raw
  if (!Array.isArray(raw) && (raw === null || raw === undefined || raw === '')) return null
  const number = Number(value)
  return Number.isFinite(number) ? valueScale(number) : null
}

/** A point of a series, from its row's middle and the pixel of its value. */
function seriesPoint(layout: SeriesLayout, index: number, at: number | null, value: unknown) {
  const { input, category } = layout
  const start = category.position(index)
  const center = start === null ? null : start + category.middle
  const [x, y] = input.layout === 'horizontal' ? [center, at] : [at, center]
  return { x, y, value, payload: input.data[index], index }
}

/** An area's base: the axis's, the series below it in its stack, or the low end of its ranges. */
function areaBase(layout: SeriesLayout, settings: SeriesSettings): number | SeriesPoint[] {
  const { input, valueScale } = layout
  const seriesBase = baseValueOf(layout.domain, settings.baseValue)
  const stacked = layout.stacks.get(settings.id)
  const lowAt = (low: (datum: unknown, index: number) => number): SeriesPoint[] =>
    input.data.map((datum, index) =>
      seriesPoint(layout, index, valueScale(low(datum, index)), undefined),
    )
  if (stacked) return lowAt((_, index) => stacked[index]![0])
  if (!input.data.some(datum => Array.isArray(valueOf(datum, settings.dataKey)))) {
    return valueScale(seriesBase)
  }
  return lowAt(datum => {
    const raw = valueOf(datum, settings.dataKey)
    return Array.isArray(raw) ? Number(raw[0]) : seriesBase
  })
}

function lineSeries(layout: SeriesLayout, settings: SeriesSettings): SeriesGeometry {
  const { input, valueScale } = layout
  const stacked = layout.stacks.get(settings.id)
  const points = input.data.map((datum, index): SeriesPoint => {
    const raw = valueOf(datum, settings.dataKey)
    return seriesPoint(layout, index, pointTop(raw, stacked?.[index], valueScale), raw)
  })
  const base =
    settings.type === 'area'
      ? areaBase(layout, settings)
      : valueScale(baseValueOf(layout.domain, settings.baseValue))
  return { settings, points, base, bars: [] }
}

// ---------------------------------------------------------------------------------------------
// The layout

/** The grid's lines on an axis: its ticks, and the plot area's edges. */
function gridLines(
  input: CartesianInput,
  axis: AxisSettings,
  rawTicks: Tick[],
  [min, max]: [number, number],
): number[] {
  // Measured in the page's own font, as recharts' grid measures them.
  const shown = input.measure ? shownTicks(input, axis, rawTicks, {}) : rawTicks
  const result = shown.map(tick => tick.coordinate)
  if (!result.includes(min)) result.push(min)
  if (!result.includes(max)) result.push(max)
  return result
}

/**
 * Everything a cartesian chart draws, in pixels. recharts' selectors, in one pass: the plot
 * area, both axes' scales and ticks, the grid, and every series' points and bars.
 */
export function cartesianGeometry(input: CartesianInput): CartesianGeometry {
  const { layout, data } = input
  const offset = plotArea(input)
  const isCategoryX = categoryAxisOf(layout) === 'x'
  const [categoryAxis, valueAxis] = isCategoryX
    ? [input.xAxis, input.yAxis]
    : [input.yAxis, input.xAxis]

  const category = categoryLayout(input, categoryAxis, axisRange(categoryAxis, offset, layout))
  const categoryTicks = data.map((_, index) => ({
    index,
    coordinate: (category.position(index) ?? 0) + category.middle,
    value: category.values[index],
  }))

  // The value axis: the data's extent, stacked, made nice.
  const stacks = stackGroups(input)
  const { domain, niceTicks } = valueDomain(input, valueAxis, stacks)
  const valueScale = scaleLinear()
    .domain(domain)
    .range(axisRange(valueAxis, offset, layout))
  const valueAxisTicks = (
    (valueAxis.ticks as number[] | undefined) ??
    niceTicks ??
    valueScale.ticks(valueAxis.tickCount)
  )
    .map((value, index): Tick => ({ index, value, coordinate: valueScale(value) }))
    .filter(tick => Number.isFinite(tick.coordinate))

  const ownTicks = categoryAxisTicks(categoryAxis, category, categoryTicks)
  const [xTicks, yTicks] = isCategoryX ? [ownTicks, valueAxisTicks] : [valueAxisTicks, ownTicks]
  const { top, left, width, height } = offset
  const slots = barSlots(input)
  const series: SeriesLayout = { input, offset, category, valueScale, domain, stacks, slots }
  return {
    offset,
    xAxis: axisGeometry(input, offset, input.xAxis, xTicks),
    yAxis: axisGeometry(input, offset, input.yAxis, yTicks),
    categoryTicks,
    bandSize: category.bandSize,
    // The grid of a band axis sits on the band's middle, like its ticks; a point axis's on the
    // points.
    grid: {
      horizontal: gridLines(input, input.yAxis, yTicks, [top, top + height]),
      vertical: gridLines(input, input.xAxis, xTicks, [left, left + width]),
    },
    series: input.series.map(settings =>
      settings.type === 'bar' ? barSeries(series, settings) : lineSeries(series, settings),
    ),
    valueDomain: domain,
  }
}

/** The row under a pointer at `position` along the category axis: the nearest tick. */
export function activeIndexAt(
  ticks: readonly { index: number; coordinate: number }[],
  position: number,
): number | null {
  if (!ticks.length) return null
  let best = ticks[0]!
  for (const tick of ticks) {
    if (Math.abs(tick.coordinate - position) < Math.abs(best.coordinate - position)) best = tick
  }
  return best.index
}

/**
 * The row an arrow key moves to from `current`, or null where there is none. From a row that is
 * gone, as the chart has fewer rows than before, it is the last row.
 */
export function steppedIndex(current: number, step: number, count: number): number | null {
  const next = current < count ? current + step : count - 1
  return next >= 0 && next < count ? next : null
}

/** recharts' `getTooltipTranslateXY`: where the tooltip box goes on one axis. */
export function tooltipTranslate(options: {
  coordinate: number
  offset: number
  tooltipSize: number
  viewBoxStart: number
  viewBoxSize: number
  allowEscape: boolean
  reverse: boolean
  position?: number
}): number {
  const {
    coordinate,
    offset,
    tooltipSize,
    viewBoxStart,
    viewBoxSize,
    allowEscape,
    reverse,
    position,
  } = options
  if (isNumber(position)) return position
  const negative = coordinate - tooltipSize - (offset > 0 ? offset : 0)
  const positive = coordinate + offset
  if (allowEscape) return reverse ? negative : positive
  if (reverse) {
    return negative < viewBoxStart
      ? Math.max(positive, viewBoxStart)
      : Math.max(negative, viewBoxStart)
  }
  return positive + tooltipSize > viewBoxStart + viewBoxSize
    ? Math.max(negative, viewBoxStart)
    : Math.max(positive, viewBoxStart)
}

/**
 * recharts' `resolveTransitionProperty`: the tooltip box's transition as it moves, as a style
 * declaration (with a leading space), or nothing. By default (`'auto'`) it moves smoothly unless
 * the user prefers reduced motion; `true` always, `false` never.
 */
export function tooltipTransition(isAnimationActive: boolean | 'auto' = 'auto'): string {
  if (isAnimationActive === false) return ''
  if (isAnimationActive === 'auto' && prefersReducedMotion()) return ''
  return ' transition: transform 400ms ease;'
}

function prefersReducedMotion(): boolean {
  return (
    !isUndefined(globalThis.window) &&
    isFunction(window.matchMedia) &&
    window.matchMedia('(prefers-reduced-motion: reduce)').matches
  )
}
