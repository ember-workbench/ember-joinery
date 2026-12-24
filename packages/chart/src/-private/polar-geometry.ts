/*
 * The geometry of a polar chart (radar and radial bar charts), computed the way recharts 3
 * computes it, so a Joinery chart draws the same marks in the same places: the chart's ring
 * (its centre and radii, left by the margins and the legend); each polar axis's domain, scale and
 * ticks; a radar's points; and each radial bar's sector, stacked where bars share a `stackId`.
 * It also has recharts' sector and polygon paths, the path a radial label runs along, and the
 * hit test that finds the row under the pointer.
 *
 * Everything here is a pure function of the chart's settings and size.
 *
 * recharts is MIT licensed; its notice is in NOTICE, and the build keeps it in the module that
 * ships this (see rollup.config.mjs).
 */
import { isFunction, isString } from '@sindresorhus/is'
import { scaleBand, scaleLinear, scalePoint } from 'd3-scale'
import { getNiceTickValues, getTickValuesFixedDomain } from './nice-ticks.ts'
import {
  defaultAxis,
  plotArea,
  valueOf,
  type Box,
  type DataKey,
  type DomainBound,
  type Margin,
} from './cartesian.ts'
import {
  TEXT_DY,
  mathSign,
  path,
  pointOnRing,
  polarLabelOf,
  polarToCartesian,
  ringPath,
  type CirclePoint as PolarPoint,
  type PolarLabelAttrs,
  type Ring,
} from './sector-path.ts'
import { barPositions, groupStacks, isStacked, stackRows, type StackOffset } from './stacking.ts'

export { TEXT_DY, polarToCartesian }

function isNumber(value: unknown): value is number {
  return Number.isFinite(value)
}

/**
 * recharts' `getPercentValue`: a percentage of `total` (`'80%'`), or a number as is. With
 * `validate`, never more than `total`. It multiplies before it divides, as recharts does, so the
 * radii come out as recharts' do to the last digit.
 */
export function percentValue(
  value: number | string | undefined | null,
  total: number,
  fallback = 0,
  validate = false,
): number {
  if (!isString(value) && !isNumber(value)) return fallback
  let result: number
  if (isString(value) && value.includes('%')) {
    result = (total * parseFloat(value.slice(0, value.indexOf('%')))) / 100
  } else {
    result = +value
  }
  if (Number.isNaN(result)) result = fallback
  if (validate && result > total) result = total
  return result
}

// ---------------------------------------------------------------------------------------------
// Settings

export type PolarChartName = 'RadarChart' | 'RadialBarChart'
/** `centric`: categories around the ring (a radar). `radial`: categories out from the centre. */
export type PolarLayout = 'centric' | 'radial'
export type PolarAxisType = 'angleAxis' | 'radiusAxis'

/** What a polar axis does, with recharts' defaults filled in. */
export interface PolarAxisSettings {
  dataKey?: DataKey
  /** `auto` takes the layout's: category around a radar, number out from its centre. */
  type: 'auto' | 'category' | 'number'
  domain?: readonly [DomainBound, DomainBound]
  allowDecimals: boolean
  allowDataOverflow: boolean
  allowDuplicatedCategory: boolean
  /** How many ticks a number axis aims for; an angle axis has none unless given. */
  tickCount?: number
  ticks?: readonly unknown[]
  reversed: boolean
  scale: 'auto' | 'linear' | 'band' | 'point'
}

/** recharts' defaults for an angle axis (`PolarAngleAxis`, or the one a chart makes up). */
export function defaultAngleAxis(): PolarAxisSettings {
  return {
    type: 'auto',
    allowDecimals: false,
    allowDataOverflow: false,
    // PolarAngleAxis always lays its axis out as if this were false.
    allowDuplicatedCategory: false,
    reversed: false,
    scale: 'auto',
  }
}

/** recharts' defaults for a radius axis (`PolarRadiusAxis`, or the one a chart makes up). */
export function defaultRadiusAxis(): PolarAxisSettings {
  return {
    type: 'auto',
    allowDecimals: false,
    allowDataOverflow: false,
    allowDuplicatedCategory: true,
    tickCount: 5,
    reversed: false,
    scale: 'auto',
  }
}

export interface RadarSettings {
  id: string
  dataKey: DataKey
  hide: boolean
}

export interface RadialBarSettings {
  id: string
  dataKey: DataKey
  stackId?: string | number
  hide: boolean
  minPointSize: number
  barSize?: number
  maxBarSize?: number
}

export interface PolarInput {
  chartName: PolarChartName
  layout: PolarLayout
  width: number
  height: number
  margin: Required<Margin>
  /** The legend's box, once measured, which the ring makes room for. */
  legend?: {
    width: number
    height: number
    align: 'left' | 'center' | 'right'
    verticalAlign: 'top' | 'middle' | 'bottom'
    layout: 'horizontal' | 'vertical'
  }
  cx: number | string
  cy: number | string
  innerRadius: number | string
  outerRadius: number | string
  startAngle: number
  endAngle: number
  data: readonly unknown[]
  angleAxis: PolarAxisSettings
  radiusAxis: PolarAxisSettings
  radars: RadarSettings[]
  radialBars: RadialBarSettings[]
  stackOffset: StackOffset
  barGap: number | string
  barCategoryGap: number | string
  barSize?: number
  maxBarSize?: number
}

// ---------------------------------------------------------------------------------------------
// Output

/** The chart's ring: recharts' polar view box. */
export interface PolarViewBox extends Ring {
  clockWise: boolean
}

export interface PolarTick {
  index: number
  /** An angle (in degrees) on the angle axis, a radius on the radius axis. */
  coordinate: number
  value: unknown
  offset: number
}

export interface PolarAxisGeometry {
  axisType: PolarAxisType
  settings: PolarAxisSettings
  type: 'category' | 'number'
  isCategorical: boolean
  domain: unknown[]
  range: [number, number]
  /** The axis's ticks, as recharts' `selectPolarAxisTicks` gives them. */
  ticks: PolarTick[]
  /** The ticks a series lays out against (no band offset). */
  itemTicks: PolarTick[]
  /** The ticks the tooltip finds rows by. */
  tooltipTicks: PolarTick[]
  niceTicks?: number[]
  realScale: 'band' | 'point' | 'linear'
  bandwidth: number
  scale: (value: unknown) => number | undefined
}

export interface RadarPoint {
  x: number
  y: number
  cx: number
  cy: number
  radius: number
  angle: number
  name: unknown
  value: unknown
  payload: unknown
  index: number
}

export interface RadarGeometry {
  settings: RadarSettings
  points: RadarPoint[]
  isRange: boolean
  baseLinePoints: RadarPoint[]
}

export type SectorGeometry = Ring

export interface RadialBarSector extends SectorGeometry {
  index: number
  /** The bar's value: a number, or a stacked bar's `[bottom, top]`. */
  value: unknown
  payload: unknown
  /** The bar's full track, for its background. */
  background?: SectorGeometry
}

export interface RadialBarGeometry {
  settings: RadialBarSettings
  sectors: RadialBarSector[]
}

export interface PolarGeometry {
  /** The chart less its margins and legend. */
  offset: Box
  viewBox: PolarViewBox
  angleAxis: PolarAxisGeometry
  radiusAxis: PolarAxisGeometry
  /** The angle axis's ticks with those that fall on the same angle (0° and 360°) dropped. */
  angleAxisTicks: PolarTick[]
  /** The axis the tooltip follows: the angle axis around a radar, the radius axis out from it. */
  tooltipAxis: PolarAxisGeometry
  /** Its ticks: where each row sits on it. */
  tooltipTicks: PolarTick[]
  radars: RadarGeometry[]
  radialBars: RadialBarGeometry[]
}

// ---------------------------------------------------------------------------------------------
// Axes

/** recharts' `isCategoricalAxis` for a polar chart. */
function isCategoricalAxis(layout: PolarLayout, axisType: PolarAxisType): boolean {
  return (
    (layout === 'centric' && axisType === 'angleAxis') ||
    (layout === 'radial' && axisType === 'radiusAxis')
  )
}

function range(start: number, end: number): number[] {
  return Array.from({ length: Math.max(end - start, 0) }, (_, i) => start + i)
}

function hasDuplicate(values: readonly unknown[]): boolean {
  return new Set(values).size !== values.length
}

function makeNumber(value: unknown): number | undefined {
  if (value === null || value === undefined || value === '') return undefined
  const number = Number(value)
  return Number.isFinite(number) ? number : undefined
}

/** recharts' `makeDomain`: a value's extent (a pair for a range value). */
function makeDomain(value: unknown): [number, number] | undefined {
  if (Array.isArray(value)) {
    const low = makeNumber(value[0])
    const high = makeNumber(value[1])
    return low !== undefined && high !== undefined ? [low, high] : undefined
  }
  const number = makeNumber(value)
  return number === undefined ? undefined : [number, number]
}

const MIN_VALUE_REG = /^dataMin[\s]*-[\s]*([0-9]+([.]{1}[0-9]+){0,1})$/
const MAX_VALUE_REG = /^dataMax[\s]*\+[\s]*([0-9]+([.]{1}[0-9]+){0,1})$/

/** One bound of the user's domain, `low` or `high`, resolved against the data's. */
function resolveBound(
  value: DomainBound,
  which: 0 | 1,
  data: [number, number] | undefined,
): number | undefined {
  if (isNumber(value)) return value
  if (value === 'auto') {
    return data && (which === 0 ? Math.min(...data) : Math.max(...data))
  }
  if (isFunction(value)) return callBound(value, data?.[which])
  return offsetBound(value, which, data)
}

/** A bound that a function gives, or none where it throws. */
function callBound(bound: (value: number) => number, value: number | undefined) {
  if (value === undefined) return undefined
  try {
    return bound(value)
  } catch {
    return undefined
  }
}

/** The data's own bound, or `dataMin - 10` and `dataMax + 10`. */
function offsetBound(
  value: number | string,
  which: 0 | 1,
  data: [number, number] | undefined,
): number | undefined {
  const regex = which === 0 ? MIN_VALUE_REG : MAX_VALUE_REG
  const match = isString(value) ? regex.exec(value) : null
  if (!match || !data) return data?.[which]
  return which === 0 ? data[0] - Number(match[1]) : data[1] + Number(match[1])
}

/** recharts' `parseNumericalUserDomain`: the user's domain resolved against the data's. */
function parseNumericalDomain(
  definition: readonly [DomainBound, DomainBound],
  data: [number, number] | undefined,
  allowDataOverflow: boolean,
): [number, number] | undefined {
  if (!allowDataOverflow && !data) return undefined
  const low = resolveBound(definition[0], 0, data)
  const high = resolveBound(definition[1], 1, data)
  if (!isNumber(low) || !isNumber(high)) return undefined
  if (!data || allowDataOverflow) return [low, high]
  return [Math.min(low, data[0]), Math.max(high, data[1])]
}

/** recharts' `getDomainDefinition`. */
function domainDefinition(
  axis: PolarAxisSettings,
  type: 'category' | 'number',
): readonly [DomainBound, DomainBound] {
  if (axis.domain) return axis.domain
  if (axis.ticks && type === 'number') {
    const values = axis.ticks.map(makeNumber).filter(isNumber)
    return [Math.min(...values), Math.max(...values)]
  }
  return [0, 'auto']
}

interface AxisItem {
  dataKey: DataKey
}

/** recharts' `combineAppliedValues`: the values an axis lays out. */
function appliedValues(
  data: readonly unknown[],
  axis: PolarAxisSettings,
  items: readonly AxisItem[],
): unknown[] {
  if (axis.dataKey !== undefined) return data.map(row => valueOf(row, axis.dataKey))
  if (items.length) return items.flatMap(item => data.map(row => valueOf(row, item.dataKey)))
  return [...data]
}

/** What an axis is laid out from: its settings, its resolved type, and the values it shows. */
interface AxisInput {
  axisType: PolarAxisType
  settings: PolarAxisSettings
  type: 'category' | 'number'
  isCategorical: boolean
  applied: unknown[]
}

/** The type of an axis: its own, or by default the layout's. */
function axisTypeOf(settings: PolarAxisSettings, isCategorical: boolean): 'category' | 'number' {
  if (settings.type !== 'auto') return settings.type
  return isCategorical ? 'category' : 'number'
}

/** recharts' `combineAxisDomain`, for a category axis with a data key (or on the value side). */
function categoryDomain(axis: AxisInput): unknown[] {
  const { settings, applied } = axis
  const categories = applied.filter(
    value => isString(value) || isNumber(value) || value instanceof Date,
  )
  if (!settings.allowDuplicatedCategory) return [...new Set(categories)]
  return axis.isCategorical && hasDuplicate(categories) ? range(0, applied.length) : categories
}

/** The extent of what the items (and the axis's own data key) give, or none without a number. */
function valueExtent(
  data: readonly unknown[],
  dataKey: DataKey | undefined,
  items: readonly AxisItem[],
): [number, number] | undefined {
  let low = Infinity
  let high = -Infinity
  const extend = (value: unknown) => {
    const extent = makeDomain(value)
    if (!extent) return
    low = Math.min(low, extent[0])
    high = Math.max(high, extent[1])
  }
  for (const row of data) {
    for (const item of items) extend(valueOf(row, dataKey ?? item.dataKey))
  }
  if (dataKey !== undefined) for (const row of data) extend(valueOf(row, dataKey))
  return isNumber(low) && isNumber(high) ? [low, high] : undefined
}

/** recharts' `combineAxisDomain`, before the nice ticks. */
function axisDomain(input: PolarInput, axis: AxisInput, items: readonly AxisItem[]): unknown[] {
  const { settings, type } = axis
  if (axis.isCategorical && settings.dataKey === undefined) return range(0, input.data.length)
  if (type === 'category') return categoryDomain(axis)
  if (input.stackOffset === 'expand') return [0, 1]
  // combineNumericalDomain: the items' values (and the axis's own data key's); a polar chart
  // leaves stacking out of its domain, as recharts does.
  const extent = valueExtent(input.data, settings.dataKey, items)
  const definition = domainDefinition(settings, type)
  return parseNumericalDomain(definition, extent, settings.allowDataOverflow) ?? []
}

type RealScale = 'band' | 'point' | 'linear'

/** recharts' `combineRealScaleType`. */
function realScaleOf({ settings, type }: AxisInput): RealScale {
  if (settings.scale !== 'auto') return settings.scale
  return type === 'category' ? 'band' : 'linear'
}

const isNumericPair = (domain: readonly unknown[]): domain is [number, number] =>
  domain.length === 2 && isNumber(domain[0]) && isNumber(domain[1])

/** recharts' `combineNiceTicks`. */
function niceTicksOf(
  { settings, type }: AxisInput,
  realScale: RealScale,
  domain: readonly unknown[],
): number[] | undefined {
  const { tickCount, allowDecimals } = settings
  if (realScale !== 'linear' || !tickCount || !isNumericPair(domain)) return undefined
  if (domainDefinition(settings, type).includes('auto')) {
    return getNiceTickValues(domain, tickCount, allowDecimals)
  }
  return type === 'number' ? getTickValuesFixedDomain(domain, tickCount, allowDecimals) : undefined
}

/** The domain with the nice ticks in it. The angle axis's domain does not grow. */
function extendedDomain(
  { axisType, type }: AxisInput,
  domain: unknown[],
  niceTicks: readonly number[] | undefined,
): unknown[] {
  if (axisType === 'angleAxis' || type !== 'number') return domain
  if (!isNumericPair(domain) || !niceTicks?.length) return domain
  return [Math.min(domain[0], niceTicks[0]!), Math.max(domain[1], niceTicks[niceTicks.length - 1]!)]
}

/** The range of an axis: the angles, or the radii; then `reversed`. */
function axisRangeOf(input: PolarInput, { axisType, settings }: AxisInput): [number, number] {
  const viewBox = viewBoxOf(input)
  const [start, end] =
    axisType === 'angleAxis'
      ? [input.startAngle, input.endAngle]
      : [viewBox.innerRadius, viewBox.outerRadius]
  return settings.reversed ? [end, start] : [start, end]
}

interface AxisScale {
  bandwidth: number
  scale: (value: unknown) => number | undefined
  /** A linear scale's own ticks. */
  ticks?: (count?: number) => number[]
}

function axisScale(
  realScale: RealScale,
  domain: unknown[],
  axisRange: [number, number],
): AxisScale {
  if (realScale === 'linear') {
    const linear = scaleLinear()
      .domain(domain as [number, number])
      .range(axisRange)
    return {
      bandwidth: 0,
      scale: value => {
        const number = makeNumber(value)
        return number === undefined ? undefined : linear(number)
      },
      ticks: count => linear.ticks(count),
    }
  }
  const band = (realScale === 'band' ? scaleBand<string>() : scalePoint<string>())
    .domain(domain.map(value => value as string))
    .range(axisRange)
  return { bandwidth: band.bandwidth(), scale: value => band(value as string) }
}

/** recharts' `combineDuplicateDomain`: every value, where a category is there more than once. */
function duplicateDomainOf({ settings, type, isCategorical, applied }: AxisInput) {
  const isKept =
    settings.dataKey !== undefined &&
    isCategorical &&
    type === 'category' &&
    settings.allowDuplicatedCategory
  return isKept && hasDuplicate(applied) ? applied : undefined
}

/** recharts' `combineCategoricalDomain`: every value, on a number axis or a scale by name. */
function categoricalDomainOf({ settings, type, isCategorical, applied }: AxisInput) {
  const isListed = settings.dataKey !== undefined && isCategorical
  return isListed && (type === 'number' || settings.scale !== 'auto') ? applied : undefined
}

/** A tick before its place: its value, and where the scale puts it. */
type RawTick = [value: unknown, scaled: number | undefined]

/** The lists of ticks of an axis, by who reads them. */
interface TickSource {
  axis: AxisInput
  domain: unknown[]
  niceTicks: number[] | undefined
  scale: AxisScale
}

/**
 * An axis's ticks. The mode `axis` is recharts' combineAxisTicks, `item` its
 * combineGraphicalItemTicks, and `tooltip` its combineTicksOfTooltipAxis. They differ in whether
 * they take the axis's own and nice ticks, and a linear scale's.
 */
function rawTicks(source: TickSource, mode: 'axis' | 'item' | 'tooltip'): RawTick[] {
  const { axis, domain, niceTicks } = source
  const { scale, ticks } = source.scale
  const duplicates = duplicateDomainOf(axis)
  const own = mode === 'axis' ? (axis.settings.ticks ?? niceTicks) : undefined
  if (own) {
    return own.map(entry => [entry, scale(duplicates ? duplicates.indexOf(entry) : entry)])
  }
  const categorical = categoricalDomainOf(axis)
  if (categorical) return categorical.map(entry => [entry, scale(entry)])
  if (ticks && mode !== 'tooltip') {
    return ticks(axis.settings.tickCount).map(entry => [entry, scale(entry)])
  }
  return domain.map(entry => [duplicates ? duplicates[entry as number] : entry, scale(entry)])
}

/** The ticks the scale has a place for, each moved by `offset`. */
function placedTicks(raw: readonly RawTick[], offset: number): PolarTick[] {
  return raw.flatMap(([value, scaled], index) =>
    isNumber(scaled) ? [{ index, coordinate: scaled + offset, value, offset }] : [],
  )
}

/**
 * How far a tick is from where its scale puts it: a band's ticks sit at its middle; around the
 * ring, recharts moves them a whole band along, in the direction the angles run.
 */
function tickOffset(axis: AxisInput, realScale: RealScale, bandwidth: number, sign: number) {
  const half = axis.type === 'category' && realScale !== 'linear' ? bandwidth / 2 : 0
  return axis.axisType === 'angleAxis' ? sign * 2 * half : half
}

function resolveAxis(
  input: PolarInput,
  axisType: PolarAxisType,
  items: readonly AxisItem[],
): PolarAxisGeometry {
  const settings = axisType === 'angleAxis' ? input.angleAxis : input.radiusAxis
  const isCategorical = isCategoricalAxis(input.layout, axisType)
  const type = axisTypeOf(settings, isCategorical)
  const applied = appliedValues(input.data, settings, items)
  const axis: AxisInput = { axisType, settings, type, isCategorical, applied }

  const ownDomain = axisDomain(input, axis, items)
  const realScale = realScaleOf(axis)
  const niceTicks = niceTicksOf(axis, realScale, ownDomain)
  const domain = extendedDomain(axis, ownDomain, niceTicks)
  const axisRange = axisRangeOf(input, axis)
  const scale = axisScale(realScale, domain, axisRange)

  const source: TickSource = { axis, domain, niceTicks, scale }
  const sign = mathSign(axisRange[0] - axisRange[1])
  const offset = tickOffset(axis, realScale, scale.bandwidth, sign)
  return {
    axisType,
    settings,
    type,
    isCategorical,
    domain,
    range: axisRange,
    ticks: placedTicks(rawTicks(source, 'axis'), offset),
    itemTicks: axisRange[0] === axisRange[1] ? [] : placedTicks(rawTicks(source, 'item'), 0),
    tooltipTicks: placedTicks(rawTicks(source, 'tooltip'), offset),
    bandwidth: scale.bandwidth,
    scale: scale.scale,
    niceTicks,
    realScale,
  }
}

/** recharts' `getBandSizeOfAxis`. */
function bandSizeOf(
  axis: PolarAxisGeometry,
  ticks: readonly PolarTick[],
  isBar: boolean,
): number | undefined {
  if (axis.bandwidth && (!isBar || axis.bandwidth > 0)) return axis.bandwidth
  if (ticks.length >= 2) {
    const sorted = [...ticks].sort((a, b) => a.coordinate - b.coordinate)
    let size = Infinity
    for (let i = 1; i < sorted.length; i++) {
      size = Math.min(sorted[i]!.coordinate - sorted[i - 1]!.coordinate, size)
    }
    return size === Infinity ? 0 : size
  }
  return isBar ? undefined : 0
}

// ---------------------------------------------------------------------------------------------
// The ring

function offsetOf(input: PolarInput): Box {
  return plotArea({
    width: input.width,
    height: input.height,
    margin: input.margin,
    xAxis: defaultAxis('x', true),
    yAxis: defaultAxis('y', true),
    legend: input.legend,
  })
}

/** recharts' `selectPolarViewBox`: the ring's centre, radii and angles. */
export function viewBoxOf(input: PolarInput): PolarViewBox {
  const offset = offsetOf(input)
  const maxRadius =
    Math.min(
      Math.abs(input.width - offset.left - offset.right),
      Math.abs(input.height - offset.top - offset.bottom),
    ) / 2
  return {
    cx: percentValue(input.cx, input.width, input.width / 2),
    cy: percentValue(input.cy, input.height, input.height / 2),
    innerRadius: percentValue(input.innerRadius, maxRadius, 0),
    outerRadius: percentValue(input.outerRadius, maxRadius, maxRadius * 0.8),
    startAngle: input.startAngle,
    endAngle: input.endAngle,
    clockWise: false,
  }
}

// ---------------------------------------------------------------------------------------------
// Stacking and bars

const stackKey = (bar: RadialBarSettings): string => String(bar.stackId)

interface BarSlot {
  ids: string[]
  barSize?: number
}

/** recharts' `combineBarSizeList`: one slot per stack, and one per unstacked bar. */
function barSlots(bars: readonly RadialBarSettings[], globalSize: number | undefined): BarSlot[] {
  const alone = bars.filter(bar => !isStacked(bar)).map(bar => [bar])
  return [...groupStacks(bars, stackKey).values(), ...alone].map(members => ({
    ids: members.map(bar => bar.id),
    barSize: members[0]!.barSize ?? globalSize,
  }))
}

/** recharts' `truncateByDomain`: a stacked bar cut to the axis's domain. */
function truncateByDomain(value: [number, number], domain: unknown[]): [number, number] {
  const [a, b] = domain
  if (!isNumber(a) || !isNumber(b)) return value
  const min = Math.min(a, b)
  const max = Math.max(a, b)
  const result: [number, number] = [value[0], value[1]]
  if (!isNumber(value[0]) || value[0] < min) result[0] = min
  if (!isNumber(value[1]) || value[1] > max) result[1] = max
  if (result[0] > max) result[0] = max
  if (result[1] < min) result[1] = min
  return result
}

/** recharts' `getBaseValueOfBar`: where an unstacked bar starts on the number axis. */
function baseValueOf(axis: PolarAxisGeometry): unknown {
  const [a, b] = axis.domain
  if (axis.type === 'number' && isNumber(a) && isNumber(b)) {
    const min = Math.min(a, b)
    const max = Math.max(a, b)
    if (min <= 0 && max >= 0) return 0
    return max < 0 ? max : min
  }
  return axis.domain[0]
}

/** recharts' `getCateCoordinateOfBar`: where a bar starts on the category axis. */
function categoryCoordinateOf(
  { categoryAxis, bandSize }: BarLayout,
  row: unknown,
  index: number,
  offset: number,
): number | null {
  if (categoryAxis.type === 'category') {
    const tick = categoryAxis.itemTicks[index]
    return tick ? tick.coordinate + offset : null
  }
  const value = valueOf(row, categoryAxis.settings.dataKey, categoryAxis.domain[index])
  if (value === null || value === undefined) return null
  const scaled = categoryAxis.scale(value)
  return isNumber(scaled) ? scaled - bandSize / 2 + offset : null
}

// ---------------------------------------------------------------------------------------------
// Radars

/** The radius of a value, or 0 for none. */
function radiusOf(axis: PolarAxisGeometry, value: unknown): number {
  return value === null || value === undefined ? 0 : (axis.scale(value) ?? 0)
}

/** recharts' `computeRadarPoints`. */
function radarGeometry(input: PolarInput, axes: PolarAxes, settings: RadarSettings): RadarGeometry {
  const { viewBox, angleAxis, radiusAxis } = axes
  const { cx, cy } = viewBox
  const bandAxis = input.layout === 'radial' ? radiusAxis : angleAxis
  const angleBand =
    angleAxis.type === 'number' ? 0 : (bandSizeOf(bandAxis, bandAxis.ticks, false) ?? 0)
  const points = input.data.map((row, index): RadarPoint => {
    const name = valueOf(row, angleAxis.settings.dataKey, index)
    const value = valueOf(row, settings.dataKey)
    const angle = (angleAxis.scale(name) ?? 0) + angleBand
    const radius = radiusOf(radiusAxis, Array.isArray(value) ? value[value.length - 1] : value)
    const point = polarToCartesian(cx, cy, radius, angle)
    return { ...point, cx, cy, radius, angle, name, value, payload: row, index }
  })
  const isRange = points.some(({ value }) => Array.isArray(value) && value.length >= 2)
  return { settings, points, isRange, baseLinePoints: isRange ? points.map(baseOf) : [] }

  /** The point at the low end of a range value. */
  function baseOf(point: RadarPoint): RadarPoint {
    if (!Array.isArray(point.value)) return point
    const radius = radiusOf(radiusAxis, point.value[0])
    return { ...point, radius, ...polarToCartesian(cx, cy, radius, point.angle) }
  }
}

// ---------------------------------------------------------------------------------------------
// Radial bars

/** The ring and its two axes. */
interface PolarAxes {
  viewBox: PolarViewBox
  angleAxis: PolarAxisGeometry
  radiusAxis: PolarAxisGeometry
}

/** What every radial bar of a chart is laid out with. */
interface BarLayout {
  input: PolarInput
  axes: PolarAxes
  categoryAxis: PolarAxisGeometry
  numericAxis: PolarAxisGeometry
  /** The width of a category's band: as a bar sees it, and as the axis does. */
  barBandSize: number
  bandSize: number
  slots: BarSlot[]
  stacks: Map<string, [number, number][]>
  baseValue: unknown
}

function barLayout(
  input: PolarInput,
  axes: PolarAxes,
  bars: readonly RadialBarSettings[],
): BarLayout {
  const [categoryAxis, numericAxis] =
    input.layout === 'centric'
      ? [axes.angleAxis, axes.radiusAxis]
      : [axes.radiusAxis, axes.angleAxis]
  return {
    input,
    axes,
    categoryAxis,
    numericAxis,
    barBandSize: bandSizeOf(categoryAxis, categoryAxis.itemTicks, true) ?? input.maxBarSize ?? 0,
    bandSize: bandSizeOf(categoryAxis, categoryAxis.itemTicks, false) ?? 0,
    slots: barSlots(bars, input.barSize),
    stacks: stackRows(
      groupStacks(bars, stackKey),
      input.data,
      input.stackOffset,
      (row, bar) => makeNumber(valueOf(row, bar.dataKey)) ?? 0,
    ),
    baseValue: baseValueOf(numericAxis),
  }
}

/** Where a bar goes in its band, or undefined for one with no slot. */
function barPositionOf(layout: BarLayout, settings: RadialBarSettings) {
  const { input, slots, barBandSize, bandSize } = layout
  const size = barBandSize !== bandSize ? barBandSize : bandSize
  const position = barPositions({
    bandSize: size,
    slots,
    gap: percentValue(input.barGap, size, 0, true),
    categoryGap: percentValue(input.barCategoryGap, size, 0, true),
    maxBarSize: settings.maxBarSize ?? input.maxBarSize,
  })[slots.findIndex(slot => slot.ids.includes(settings.id))]
  if (!position || barBandSize === bandSize) return position
  return { ...position, offset: position.offset - barBandSize / 2 }
}

/** A bar's two values on the number axis: where it starts, and where it ends. */
function barValueOf(
  layout: BarLayout,
  settings: RadialBarSettings,
  row: unknown,
  stacked: [number, number] | undefined,
): [unknown, unknown] {
  if (stacked) return truncateByDomain(stacked, layout.numericAxis.domain)
  const raw = valueOf(row, settings.dataKey)
  return Array.isArray(raw) ? [raw[0], raw[1]] : [layout.baseValue, raw]
}

/** The end of a bar, moved out where the bar is shorter than its `minPointSize`. */
function withLeastSize(start: number, end: number, least: number): number {
  const min = Math.abs(least)
  const delta = end - start
  if (!(min > 0) || !(Math.abs(delta) < min)) return end
  return end + mathSign(delta || least) * (min - Math.abs(delta))
}

/** One bar to lay out: its row, its place in the band, its values and its least size. */
interface BarItem {
  row: unknown
  index: number
  position: { offset: number; size: number }
  value: [unknown, unknown]
  minPointSize: number
}

/** A radial bar's sector, out from the centre: the angles are its value. */
function radialSector(layout: BarLayout, item: BarItem): (Ring & { background?: Ring }) | null {
  const { input, axes } = layout
  const { cx, cy } = axes.viewBox
  const { scale } = axes.angleAxis
  const startAngle = scale(item.value[0]) ?? input.startAngle
  const endAngle = scale(item.value[1]) ?? input.endAngle
  const innerRadius = categoryCoordinateOf(layout, item.row, item.index, item.position.offset)
  if (!isNumber(innerRadius)) return null
  const outerRadius = innerRadius + item.position.size
  return {
    cx,
    cy,
    innerRadius,
    outerRadius,
    startAngle,
    endAngle: withLeastSize(startAngle, endAngle, item.minPointSize),
    background: {
      cx,
      cy,
      innerRadius,
      outerRadius,
      startAngle: input.startAngle,
      endAngle: input.endAngle,
    },
  }
}

/** A bar's sector around the ring: the radii are its value. */
function centricSector(layout: BarLayout, item: BarItem): (Ring & { background?: Ring }) | null {
  const { cx, cy } = layout.axes.viewBox
  const { scale } = layout.axes.radiusAxis
  const innerRadius = scale(item.value[0])
  const outerRadius = scale(item.value[1])
  const startAngle = categoryCoordinateOf(layout, item.row, item.index, item.position.offset)
  if (!isNumber(innerRadius) || !isNumber(outerRadius) || !isNumber(startAngle)) return null
  return {
    cx,
    cy,
    innerRadius,
    outerRadius: withLeastSize(innerRadius, outerRadius, item.minPointSize),
    startAngle,
    endAngle: startAngle + item.position.size,
    background: undefined,
  }
}

const isDrawable = (ring: Ring): boolean =>
  [ring.innerRadius, ring.outerRadius, ring.startAngle, ring.endAngle].every(isNumber)

/** recharts' `computeRadialBarDataItems`. */
function radialBarGeometry(layout: BarLayout, settings: RadialBarSettings): RadialBarGeometry {
  const position = settings.hide ? undefined : barPositionOf(layout, settings)
  if (!position) return { settings, sectors: [] }
  const stacked = layout.stacks.get(settings.id)
  const sectorOf = layout.input.layout === 'radial' ? radialSector : centricSector
  const sectors = layout.input.data.flatMap((row, index): RadialBarSector[] => {
    const value = barValueOf(layout, settings, row, stacked?.[index])
    const { minPointSize } = settings
    const ring = sectorOf(layout, { row, index, position, value, minPointSize })
    if (!ring || !isDrawable(ring)) return []
    return [{ index, value: stacked ? value : value[1], payload: row, ...ring }]
  })
  return { settings, sectors }
}

// ---------------------------------------------------------------------------------------------
// The layout

/** recharts' `selectPolarAngleAxisTicks`: around a full circle, 0° and 360° are one tick. */
function ticksAround(ticks: readonly PolarTick[]): PolarTick[] {
  const seen = new Set<number>()
  return ticks.filter(tick => {
    const normalized = (tick.coordinate + 360) % 360
    if (seen.has(normalized)) return false
    seen.add(normalized)
    return true
  })
}

export function polarGeometry(input: PolarInput): PolarGeometry {
  const visibleBars = input.radialBars.filter(bar => !bar.hide)
  const items: AxisItem[] = [...input.radars.filter(radar => !radar.hide), ...visibleBars]
  const axes: PolarAxes = {
    viewBox: viewBoxOf(input),
    angleAxis: resolveAxis(input, 'angleAxis', items),
    radiusAxis: resolveAxis(input, 'radiusAxis', items),
  }
  const layout = barLayout(input, axes, visibleBars)
  const tooltipAxis = layout.categoryAxis
  return {
    offset: offsetOf(input),
    ...axes,
    angleAxisTicks: ticksAround(axes.angleAxis.ticks),
    tooltipAxis,
    tooltipTicks: tooltipAxis.tooltipTicks,
    radars: input.radars.map(settings => radarGeometry(input, axes, settings)),
    radialBars: input.radialBars.map(settings => radialBarGeometry(layout, settings)),
  }
}

// ---------------------------------------------------------------------------------------------
// Paths

/** recharts' `getSinglePolygonPath`, for points that are all defined. */
function polygonSegmentPath(points: readonly PolarPoint[]): string {
  return points.reduce(
    (d, point, index) => path`${d}${index === 0 ? 'M' : 'L'}${point.x},${point.y}`,
    '',
  )
}

/**
 * recharts' `Polygon` path through `points`, back to the first and closed. A point that isn't a
 * number breaks the outline, unless `connectNulls` joins over it.
 */
export function polygonPath(
  points: readonly { x: number | null; y: number | null }[],
  connectNulls = false,
): string | null {
  const [first] = points
  if (!first) return null
  const segments: PolarPoint[][] = [[]]
  for (const point of points) {
    const last = segments[segments.length - 1]!
    if (isPoint(point)) last.push(point)
    else if (last.length) segments.push([])
  }
  if (isPoint(first)) segments[segments.length - 1]!.push(first)
  if (!segments[segments.length - 1]!.length) segments.pop()
  const drawn = connectNulls ? [segments.flat()] : segments
  const d = drawn.map(polygonSegmentPath).join('')
  return drawn.length === 1 ? `${d}Z` : d
}

function isPoint(point: { x: number | null; y: number | null }): point is PolarPoint {
  return isNumber(point.x) && isNumber(point.y)
}

/** recharts' `getRanglePath`: a ring between a range radar's outline and its baseline. */
export function rangePolygonPath(
  points: readonly PolarPoint[],
  baseLinePoints: readonly PolarPoint[],
  connectNulls = false,
): string {
  const outer = polygonPath(points, connectNulls) ?? ''
  const inner = polygonPath([...baseLinePoints].reverse(), connectNulls) ?? ''
  return `${outer.endsWith('Z') ? outer.slice(0, -1) : outer}L${inner.slice(1)}`
}

/** A polar grid's polygon at `radius`, through `angles` (recharts' `getPolygonPath`, unrounded). */
export function gridPolygonPath(
  radius: number,
  cx: number,
  cy: number,
  angles: readonly number[],
): string {
  let d = ''
  angles.forEach((angle, i) => {
    const point = polarToCartesian(cx, cy, radius, angle)
    d += `${i ? 'L' : 'M'} ${point.x},${point.y}`
  })
  return `${d}Z`
}

/**
 * recharts' `Sector` path: a ring segment from `startAngle` to `endAngle`, its corners rounded by
 * `cornerRadius` (a number, or a percentage of the ring's width). Null where recharts draws
 * nothing: an empty angle, or an outer radius inside the inner one.
 */
export function sectorPath(
  sector: SectorGeometry & {
    cornerRadius?: number | string
    forceCornerRadius?: boolean
    cornerIsExternal?: boolean
  },
): string | null {
  return ringPath(sector, width => percentValue(sector.cornerRadius ?? 0, width, 0, true))
}

// ---------------------------------------------------------------------------------------------
// Labels

/** Where a label sits against a sector (or the ring): recharts' polar positions. */
export type PolarPosition =
  | 'insideStart'
  | 'insideEnd'
  | 'end'
  | 'outside'
  | 'center'
  | 'centerTop'
  | 'centerBottom'
  | 'middle'

/**
 * recharts' `renderRadialLabel`: the arc a label along a sector (`insideStart`, `insideEnd`,
 * `end`) runs on, as a `<textPath>`'s path.
 */
export function radialLabelPath(
  viewBox: SectorGeometry & { clockWise?: boolean },
  position: 'insideStart' | 'insideEnd' | 'end',
  offset: number,
): string {
  const { cx, cy, innerRadius, outerRadius, startAngle, endAngle } = viewBox
  const clockWise = viewBox.clockWise ?? false
  const radius = (innerRadius + outerRadius) / 2
  const delta = mathSign(endAngle - startAngle) * Math.min(Math.abs(endAngle - startAngle), 360)
  const sign = delta >= 0 ? 1 : -1
  let labelAngle: number
  let direction: boolean
  if (position === 'insideStart') {
    labelAngle = startAngle + sign * offset
    direction = clockWise
  } else if (position === 'insideEnd') {
    labelAngle = endAngle - sign * offset
    direction = !clockWise
  } else {
    labelAngle = endAngle + sign * offset
    direction = clockWise
  }
  direction = delta <= 0 ? direction : !direction
  const start = polarToCartesian(cx, cy, radius, labelAngle)
  const end = polarToCartesian(cx, cy, radius, labelAngle + (direction ? 1 : -1) * 359)
  return `M${start.x},${start.y}
    A${radius},${radius},0,1,${direction ? 0 : 1},
    ${end.x},${end.y}`
}

/** recharts' `getAttrsOfPolarLabel`: where a label sits against a sector, and its anchors. */
export function polarLabelAttrs(
  viewBox: SectorGeometry,
  offset: number,
  position: Exclude<PolarPosition, 'insideStart' | 'insideEnd' | 'end'> | undefined,
): PolarLabelAttrs {
  return polarLabelOf(viewBox, offset, position)
}

// ---------------------------------------------------------------------------------------------
// The pointer

/** recharts' `inRangeOfSector`: the pointer's radius and angle, when it is on the ring. */
export function inRangeOfSector(
  point: PolarPoint,
  viewBox: PolarViewBox,
): { radius: number; angle: number } | null {
  return pointOnRing(point, viewBox)
}

/** Whether a coordinate is between two others, the higher one included. */
const isUpTo = (coordinate: number, low: number, high: number): boolean =>
  coordinate > low && coordinate <= high

/** Whether a coordinate is nearest to a tick where the ring's ends meet, between its neighbours. */
function isNearestAtSeam(
  coordinate: number,
  [before, cur, after]: [number, number, number],
  [start, end]: readonly [number, number],
): boolean {
  let same: number
  let from: number
  let to: number
  // The tick, or the one after it, a turn further on.
  if (mathSign(after - cur) === mathSign(end - start)) {
    same = after
    from = cur + end - start
    to = (from + before) / 2
  } else {
    same = before
    from = cur
    to = (after + end - start + cur) / 2
  }
  const middle = (same + cur) / 2
  return (
    isUpTo(coordinate, Math.min(cur, middle), Math.max(cur, middle)) ||
    (coordinate >= Math.min(from, to) && coordinate <= Math.max(from, to))
  )
}

/** The nearest tick around a full circle, whose first and last ticks are neighbours. */
function tickAround(
  coordinate: number,
  ticks: readonly PolarTick[],
  axisRange: readonly [number, number],
) {
  return ticks.find((tick, i) => {
    const cur = tick.coordinate
    const before = ticks[i > 0 ? i - 1 : ticks.length - 1]!.coordinate
    const after = ticks[i < ticks.length - 1 ? i + 1 : 0]!.coordinate
    if (mathSign(cur - before) !== mathSign(after - cur)) {
      return isNearestAtSeam(coordinate, [before, cur, after], axisRange)
    }
    const low = (Math.min(before, after) + cur) / 2
    return isUpTo(coordinate, low, (Math.max(before, after) + cur) / 2)
  })
}

/** The nearest tick along a line. */
function tickAlong(coordinate: number, ticks: readonly PolarTick[]) {
  const sorted = [...ticks].sort((a, b) => a.coordinate - b.coordinate)
  return sorted.find((tick, i) => {
    const next = sorted[i + 1]
    const prev = sorted[i - 1]
    const isAbove = !prev || coordinate > (tick.coordinate + prev.coordinate) / 2
    return isAbove && (!next || coordinate <= (tick.coordinate + next.coordinate) / 2)
  })
}

/**
 * recharts' `calculateActiveTickIndex`: the row whose tick is nearest `coordinate` (an angle
 * or a radius), going round the circle on a full-circle angle axis. -1 for none.
 */
export function activeTickIndex(
  coordinate: number,
  ticks: readonly PolarTick[],
  axisType: PolarAxisType,
  axisRange: readonly [number, number],
): number {
  if (ticks.length <= 1) return 0
  const turn = axisRange[1] - axisRange[0]
  const isFullCircle = axisType === 'angleAxis' && Math.abs(Math.abs(turn) - 360) <= 1e-6
  const tick = isFullCircle
    ? tickAround(coordinate, ticks, axisRange)
    : tickAlong(coordinate, ticks)
  return tick?.index ?? -1
}
