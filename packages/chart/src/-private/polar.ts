/*
 * The geometry of a pie chart, computed the way recharts 3 computes it, so a Joinery pie draws
 * the same sectors, labels and label lines in the same places: each sector's angles and radii
 * (recharts' `computePieSectors`), a sector's path (its `Sector`, with or without rounded
 * corners), where a pie's labels go (its `PieLabels` and polar `Label`), and which sector a
 * point falls in (`inRangeOfSector`).
 *
 * recharts is MIT licensed; its notice is in NOTICE, and the build keeps it in the module that
 * ships this (see rollup.config.mjs).
 */
import { isFunction, isNumber, isString } from '@sindresorhus/is'
import { valueOf, type DataKey } from './cartesian.ts'
import {
  mathSign,
  pointOnRing,
  polarLabelOf,
  polarToCartesian,
  ringPath,
  round4,
  type CirclePoint as Point,
  type PolarLabelAttrs,
  type Ring,
} from './sector-path.ts'

/**
 * recharts' `getPercentValue`: a percentage of `total` (`'80%'`), or a number as is. With
 * `validate`, a value over the total is the total.
 */
export function percentOf(
  value: number | string | undefined | null,
  total: number,
  fallback = 0,
  validate = false,
): number {
  if (!isNumber(value) && !isString(value)) return fallback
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
// Sectors

/** The geometry a sector is drawn from. */
export interface SectorGeometry extends Ring {
  /** Rounds the corners: a number, or a percentage of the ring's width. */
  cornerRadius?: number | string
  forceCornerRadius?: boolean
  cornerIsExternal?: boolean
}

/**
 * A sector's path, as recharts' `Sector` draws it, or null where it draws nothing (an outer
 * radius inside the inner one, or no angle).
 */
export function sectorD(sector: SectorGeometry): string | null {
  return ringPath(sector, width => percentOf(sector.cornerRadius ?? 0, width, 0, true))
}

// ---------------------------------------------------------------------------------------------
// Pies

/** What a pie does, with recharts' defaults filled in. */
export interface PieSettings {
  dataKey: DataKey
  nameKey: DataKey
  name?: string
  cx: number | string
  cy: number | string
  innerRadius: number | string
  outerRadius: number | string | ((datum: unknown) => number | string)
  startAngle: number
  endAngle: number
  paddingAngle: number
  minAngle: number
  cornerRadius?: number | string
  maxRadius?: number
  /** The sectors' fill where neither the row nor a `Cell` gives one. */
  fill: string
}

/** recharts' defaults for a `Pie`. */
export const PIE_DEFAULTS = {
  cx: '50%',
  cy: '50%',
  dataKey: 'value',
  nameKey: 'name',
  startAngle: 0,
  endAngle: 360,
  innerRadius: 0,
  outerRadius: '80%',
  paddingAngle: 0,
  minAngle: 0,
  fill: '#808080',
  stroke: '#fff',
} as const

/** A sector of a pie, as recharts computes it. */
export interface PieSector {
  index: number
  cx: number
  cy: number
  innerRadius: number
  outerRadius: number
  maxRadius: number
  startAngle: number
  endAngle: number
  midAngle: number
  middleRadius: number
  paddingAngle: number
  percent: number
  cornerRadius?: number | string
  value: number
  /** The row's name (its `nameKey`), or its index. */
  name: unknown
  /** The row, with its `Cell`'s attributes over it. */
  payload: Record<string, unknown>
  /** The row's (or its `Cell`'s) fill, else the pie's. */
  fill: string
  /** Where the tooltip points for this sector: the middle of its ring, at its middle angle. */
  tooltipPosition: Point
}

/** The plot area: the chart less its margins and its legend. */
export interface Offset {
  top: number
  left: number
  width: number
  height: number
}

function deltaAngle(startAngle: number, endAngle: number): number {
  const sign = mathSign(endAngle - startAngle)
  return sign * Math.min(Math.abs(endAngle - startAngle), 360)
}

/** A row's value at `dataKey`, or `fallback` where it has none. */
function valueAt(datum: unknown, dataKey: DataKey, fallback: unknown): unknown {
  const value = valueOf(datum, dataKey)
  return value === null || value === undefined ? fallback : value
}

/** recharts' `parseCoordinateOfPie`: a pie's centre and radii in the plot area. */
function pieCoordinate(settings: PieSettings, offset: Offset, datum: unknown) {
  const { top, left, width, height } = offset
  const maxPieRadius = Math.min(Math.abs(width), Math.abs(height)) / 2
  const outer = isFunction(settings.outerRadius)
    ? settings.outerRadius(datum)
    : settings.outerRadius
  return {
    cx: left + percentOf(settings.cx, width, width / 2),
    cy: top + percentOf(settings.cy, height, height / 2),
    innerRadius: percentOf(settings.innerRadius, maxPieRadius, 0),
    outerRadius: percentOf(outer, maxPieRadius, maxPieRadius * 0.8),
    maxRadius: settings.maxRadius || Math.sqrt(width * width + height * height) / 2,
  }
}

/** The angles a pie shares between its rows. */
interface PieAngles {
  /** 1 counter-clockwise, -1 clockwise. */
  sign: number
  /** What each row with a value gets first, and what is left to share. */
  minAngle: number
  shared: number
  paddingAngle: number
}

function pieAngles(settings: PieSettings, rowCount: number, filledCount: number): PieAngles {
  const minAngle = Math.abs(settings.minAngle)
  const delta = deltaAngle(settings.startAngle, settings.endAngle)
  const absDeltaAngle = Math.abs(delta)
  const paddingAngle = rowCount <= 1 ? 0 : (settings.paddingAngle ?? 0)
  const gaps = absDeltaAngle >= 360 ? filledCount : filledCount - 1
  return {
    sign: mathSign(delta),
    minAngle,
    shared: absDeltaAngle - filledCount * minAngle - gaps * paddingAngle,
    paddingAngle,
  }
}

/** Where a row's sector starts and ends: after the one before it, by its share of the total. */
function sectorAngles(
  angles: PieAngles,
  start: number,
  previous: PieSector | undefined,
  row: { raw: unknown; percent: number },
): { startAngle: number; endAngle: number } {
  const { sign, minAngle, shared, paddingAngle } = angles
  const isFilled = row.raw !== 0
  const startAngle = previous ? previous.endAngle + sign * paddingAngle * (isFilled ? 1 : 0) : start
  const endAngle = startAngle + sign * ((isFilled ? minAngle : 0) + row.percent * shared)
  return { startAngle, endAngle }
}

const numberOf = (value: unknown): number => (isNumber(value) ? value : 0)

/**
 * recharts' `computePieSectors`: each row's sector, its angle its share of the total. A `Cell`
 * at a row's index lays its attributes (its `fill`) over the row. Undefined when the rows sum
 * to nothing.
 */
export function pieSectors(
  settings: PieSettings,
  data: readonly unknown[],
  cells: readonly Record<string, unknown>[],
  offset: Offset,
): PieSector[] | undefined {
  const { dataKey, nameKey, cornerRadius } = settings
  const filledCount = data.filter(entry => valueAt(entry, dataKey, 0) !== 0).length
  const angles = pieAngles(settings, data.length, filledCount)
  const sum = data.reduce<number>(
    (result, entry) => result + numberOf(valueAt(entry, dataKey, 0)),
    0,
  )
  if (!(sum > 0)) return undefined
  let previous: PieSector | undefined
  return data.map((entry, i) => {
    const raw = valueAt(entry, dataKey, 0)
    const value = numberOf(raw)
    const name = valueAt(entry, nameKey, i)
    const coordinate = pieCoordinate(settings, offset, entry)
    const percent = value / sum
    const payload = { ...(entry as Record<string, unknown>), ...cells[i] }
    const fill = isString(payload['fill']) ? payload['fill'] : settings.fill
    const { startAngle, endAngle } = sectorAngles(angles, settings.startAngle, previous, {
      raw,
      percent,
    })
    const midAngle = (startAngle + endAngle) / 2
    const middleRadius = (coordinate.innerRadius + coordinate.outerRadius) / 2
    previous = {
      index: i,
      ...coordinate,
      startAngle,
      endAngle,
      midAngle,
      middleRadius,
      paddingAngle: angles.sign * angles.paddingAngle,
      percent,
      cornerRadius,
      value,
      name,
      payload,
      fill,
      tooltipPosition: polarToCartesian(coordinate.cx, coordinate.cy, middleRadius, midAngle),
    }
    return previous
  })
}

/**
 * The angles recharts draws a pie's sectors at. Its animation (which ends there even when it
 * doesn't run) lays each sector after the last by its angle, rounded to four decimals, so the
 * drawn sectors carry that rounding: the last can end a hair past 360°. Labels and the tooltip
 * keep the angles `pieSectors()` computed, as recharts' do.
 */
export function drawnSectorAngles(
  sectors: readonly PieSector[],
): { startAngle: number; endAngle: number }[] {
  let current = sectors[0]?.startAngle ?? 0
  return sectors.map((sector, index) => {
    const padding = index > 0 ? sector.paddingAngle : 0
    const angle = round4(0 + 1 * (sector.endAngle - sector.startAngle))
    const startAngle = current + padding
    const endAngle = current + angle + padding
    current = endAngle
    return { startAngle, endAngle }
  })
}

// ---------------------------------------------------------------------------------------------
// Labels

export interface PieLabelPlacement {
  /** Where the text goes, and which end of it is there. */
  x: number
  y: number
  textAnchor: 'start' | 'middle' | 'end'
  /** The label line, from the sector's edge out to the text. */
  line: [Point, Point]
}

/**
 * recharts' `PieLabels`: a label out past a sector's edge (by `offsetRadius`, 20 by default), at
 * its middle angle, with a line to it, its text anchored away from the centre.
 */
export function pieLabelPlacement(sector: PieSector, offsetRadius = 20): PieLabelPlacement {
  const midAngle = (sector.startAngle + sector.endAngle) / 2
  const end = polarToCartesian(sector.cx, sector.cy, sector.outerRadius + offsetRadius, midAngle)
  const textAnchor = end.x > sector.cx ? 'start' : end.x < sector.cx ? 'end' : 'middle'
  return {
    x: end.x,
    y: end.y,
    textAnchor,
    line: [polarToCartesian(sector.cx, sector.cy, sector.outerRadius, midAngle), end],
  }
}

/** Where a polar label sits against a sector (or the chart's ring). */
export type PolarLabelPosition = 'outside' | 'center' | 'centerTop' | 'centerBottom' | 'middle'

/** A sector, or the chart's whole ring, as a polar label reads it: recharts' polar view box. */
export interface PolarViewBox extends Ring {
  clockWise: boolean
}

/** recharts' `getAttrsOfPolarLabel`: where a label sits against a sector, and how it is anchored. */
export function polarLabelPlacement(
  viewBox: Omit<PolarViewBox, 'clockWise'>,
  offset: number,
  position: PolarLabelPosition | undefined,
): PolarLabelAttrs {
  return polarLabelOf(viewBox, offset, position)
}

// ---------------------------------------------------------------------------------------------
// Hit testing

/** recharts' `inRangeOfSector`: whether a point is inside a sector's ring and angles. */
export function inSector(point: Point, sector: Omit<SectorGeometry, 'cornerRadius'>): boolean {
  return pointOnRing(point, sector) !== null
}
