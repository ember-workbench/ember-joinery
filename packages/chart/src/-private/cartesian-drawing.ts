/*
 * What a cartesian chart draws from its layout: the attributes of its grid, axes, series, labels,
 * cursor and dots, and the entries of its tooltip and legend, as recharts gives them.
 */
import type { ComponentLike } from '@glint/template'
import { isObject } from '@sindresorhus/is'
import {
  defaultAxis,
  valueOf,
  type AxisGeometry,
  type AxisSettings,
  type CartesianGeometry,
  type Layout,
  type SeriesGeometry,
  type SeriesPoint,
  type SeriesSettings,
} from './cartesian.ts'
import {
  DEFAULT_COLOR,
  LABEL_FILL,
  itemColor,
  keyOf,
  num,
  ownString,
  pointList,
  sortedByName,
  sortedByValue,
  withDefaults,
  type Point,
  type Size,
} from './chart-shared.ts'
import { dotFor, type DotRender } from './dots.ts'
import { areaPath, linePath, rectanglePath } from './paths.ts'
import {
  Area,
  Bar,
  Line,
  type BarShapeSignature,
  type CartesianGrid,
  type ChartTooltip,
  type DotArgs,
  type LabelList,
  type LabelPosition,
  type RectangleProps,
  type XAxis,
  type YAxis,
} from './parts.gts'
import type { LegendPayloadItem, TooltipPayloadItem } from '../types.ts'

/** A part that draws a series of the rows. */
export type SeriesPart = Area | Bar | Line

// ---------------------------------------------------------------------------------------------
// Settings

/** The arguments of an axis that stand for themselves, and their defaults. */
const AXIS_DEFAULTS = {
  hide: false,
  mirror: false,
  reversed: false,
  allowDataOverflow: false,
  allowDecimals: true,
  tick: true,
  tickLine: true,
  axisLine: true,
  scale: 'auto' as AxisSettings['scale'],
}

/** The arguments of an axis that are sizes and counts. */
const AXIS_NUMBERS = [
  'height',
  'width',
  'tickCount',
  'tickSize',
  'tickMargin',
  'minTickGap',
] as const

/** An axis's type without a `@type`: in a vertical chart, the axes swap. */
function axisType(axis: 'x' | 'y', layout: Layout, normal: AxisSettings['type']) {
  if (layout !== 'vertical') return normal
  return axis === 'x' ? 'number' : 'category'
}

const NO_PADDING = { left: 0, right: 0, top: 0, bottom: 0 }

function paddingOf(
  axis: 'x' | 'y',
  padding: Partial<typeof NO_PADDING> | undefined,
): AxisSettings['padding'] {
  const { left, right, top, bottom } = withDefaults(padding ?? {}, NO_PADDING)
  return axis === 'x' ? { start: left, end: right } : { start: top, end: bottom }
}

/**
 * An axis's settings: its part's arguments over recharts' defaults. Without a part, recharts'
 * implicit axes: a hidden category x-axis and a hidden number y-axis, swapped in a vertical chart.
 */
export function axisSettingsOf(
  part: XAxis | YAxis | undefined,
  axis: 'x' | 'y',
  layout: Layout,
): AxisSettings {
  const settings = defaultAxis(axis, !part)
  if (!part) {
    settings.type = axisType(axis, layout, settings.type)
    return settings
  }
  const args = part.args as XAxis['args'] & YAxis['args']
  for (const key of AXIS_NUMBERS) settings[key] = num(args[key], settings[key])
  return {
    ...settings,
    ...withDefaults(args, AXIS_DEFAULTS),
    dataKey: args.dataKey,
    type: args.type ?? axisType(axis, layout, settings.type),
    orientation: args.orientation ?? settings.orientation,
    padding: paddingOf(axis, args.padding),
    domain: args.domain,
    ticks: args.ticks,
    interval: args.interval ?? settings.interval,
    tickFormatter: args.tickFormatter,
    unit: args.unit,
    angle: num(args.angle, 0),
    stroke: args.stroke ?? settings.stroke,
  }
}

let seriesIds = 0
const ids = new WeakMap<object, string>()
function seriesId(part: object): string {
  let id = ids.get(part)
  if (!id) ids.set(part, (id = `series-${++seriesIds}`))
  return id
}

export function seriesSettingsOf(part: SeriesPart): SeriesSettings {
  const args = part.args
  return {
    id: seriesId(part),
    type: part.kind,
    dataKey: args.dataKey,
    name: args.name,
    stackId: args.stackId,
    hide: args.hide ?? false,
    baseValue: part instanceof Area ? part.args.baseValue : undefined,
    barSize: part instanceof Bar ? part.args.barSize : undefined,
    maxBarSize: part instanceof Bar ? part.args.maxBarSize : undefined,
    hasCustomShape: part instanceof Bar && part.args.shape !== undefined,
  }
}

// ---------------------------------------------------------------------------------------------
// Grid and axes

/** A line of the grid. */
export interface DrawnGridLine {
  stroke: string
  dash?: string
  x1: number
  y1: number
  x2: number
  y2: number
}

export interface DrawnGrid {
  horizontal: DrawnGridLine[]
  vertical: DrawnGridLine[]
}

export function drawGrid(part: CartesianGrid, geometry: CartesianGeometry): DrawnGrid {
  const { offset, grid } = geometry
  const args = part.args
  const common = { stroke: args.stroke ?? '#ccc', dash: args.strokeDasharray }
  const across = { x1: offset.left, x2: offset.left + offset.width }
  const down = { y1: offset.top, y2: offset.top + offset.height }
  return {
    horizontal:
      args.horizontal === false
        ? []
        : grid.horizontal.map(y => ({ ...common, ...across, y1: y, y2: y })),
    vertical:
      args.vertical === false ? [] : grid.vertical.map(x => ({ ...common, ...down, x1: x, x2: x })),
  }
}

export function drawAxis(axis: AxisGeometry, kind: 'xAxis' | 'yAxis') {
  const settings = axis.settings
  if (settings.hide) return null
  const line = { stroke: settings.stroke, fill: 'none' }
  return {
    kind,
    axisKey: kind === 'xAxis' ? ('x' as const) : ('y' as const),
    settings,
    line: settings.axisLine ? { ...axis.line, ...line } : null,
    ticks: axis.ticks.map(tick => ({
      ...tick,
      tickLine: settings.tickLine ? { ...tick.line, ...line } : null,
    })),
    showLabels: settings.tick,
    textAnchor: axis.textAnchor,
    dy: axis.dy,
    fill: settings.stroke,
  }
}

export type DrawnAxis = NonNullable<ReturnType<typeof drawAxis>>

// ---------------------------------------------------------------------------------------------
// Labels

interface Placement extends Point {
  anchor: string
  dy: string
}

export interface DrawnLabel {
  key: string
  class: string
  fillOpacity?: string | number
  stroke?: string
  fontSize?: string | number
  items: (Placement & { text: string; fill: string })[]
}

/** A bar, or a point: a box of no size. */
type LabelledBox = Point & Size

const DY = { start: '0.71em', middle: '0.355em', end: '0em' } as const

/** A label over, under, or at the inner top or bottom of its box. */
function placeAlongY(box: LabelledBox, position: LabelPosition, offset: number): Placement | null {
  const { y, height } = box
  // A bar that runs down has its foot over its head.
  const upright = height >= 0
  const gap = (upright ? 1 : -1) * offset
  const above = DY[upright ? 'end' : 'start']
  const below = DY[upright ? 'start' : 'end']
  const at = (labelY: number, dy: string) => ({
    x: box.x + box.width / 2,
    y: labelY,
    anchor: 'middle',
    dy,
  })
  switch (position) {
    case 'top':
      return at(y - gap, above)
    case 'bottom':
      return at(y + height + gap, below)
    case 'insideTop':
      return at(y + gap, below)
    case 'insideBottom':
      return at(y + height - gap, above)
    default:
      return null
  }
}

/** A label to the left or right of its box, or at its inner left or right. */
function placeAlongX(box: LabelledBox, position: LabelPosition, offset: number): Placement | null {
  const { x, width } = box
  // A bar that runs left has its foot right of its head.
  const forward = width >= 0
  const gap = (forward ? 1 : -1) * offset
  const before = forward ? 'end' : 'start'
  const after = forward ? 'start' : 'end'
  const at = (labelX: number, anchor: string) => ({
    x: labelX,
    y: box.y + box.height / 2,
    anchor,
    dy: DY.middle,
  })
  switch (position) {
    case 'left':
      return at(x - gap, before)
    case 'right':
      return at(x + width + gap, after)
    case 'insideLeft':
      return at(x + gap, after)
    case 'insideRight':
      return at(x + width - gap, before)
    default:
      return null
  }
}

/** Where a label sits against its point (a zero-size box) or bar, as recharts' Label places it. */
export function labelPlacement(
  box: LabelledBox,
  position: LabelPosition,
  offset: number,
): Placement {
  return (
    placeAlongY(box, position, offset) ??
    placeAlongX(box, position, offset) ?? {
      x: box.x + box.width / 2,
      y: box.y + box.height / 2,
      anchor: 'middle',
      dy: DY.middle,
    }
  )
}

type DrawnPoint = SeriesPoint & Point

/** Whether a point has a value: a series draws no other. */
function isDrawn(point: SeriesPoint | undefined): point is DrawnPoint {
  return point !== undefined && point.x !== null && point.y !== null
}

function drawnPoints(points: readonly SeriesPoint[]): DrawnPoint[] {
  return points.filter(isDrawn)
}

interface Labelled {
  box: LabelledBox
  payload: unknown
  value: unknown
  fill: string | undefined
}

/**
 * What a series' labels sit against. A bar's label takes the bar's own fill (its row's or its
 * Cell's), as recharts' does; a point's has none.
 */
function labelledBoxes(
  part: SeriesPart,
  drawn: SeriesGeometry,
  bars: readonly RectangleProps[],
): Labelled[] {
  if (part instanceof Bar) {
    return drawn.bars.map((bar, index) => ({
      box: bar,
      payload: bar.payload,
      value: bar.value,
      fill: ownString(bars[index]?.payload, 'fill'),
    }))
  }
  return drawnPoints(drawn.points).map(point => ({
    box: { x: point.x, y: point.y, width: 0, height: 0 },
    payload: point.payload,
    value: point.value,
    fill: undefined,
  }))
}

function labelText(args: LabelList['args'], payload: unknown, value: unknown): string {
  const raw = args.dataKey !== undefined ? valueOf(payload, args.dataKey) : value
  const shown = args.formatter ? args.formatter(raw as never) : raw
  return String(shown ?? '')
}

function drawLabels(
  part: SeriesPart,
  drawn: SeriesGeometry,
  bars: readonly RectangleProps[],
): DrawnLabel[] {
  return part.labels.items.map((label: LabelList, i) => {
    const args = label.args
    const offset = num(args.offset, 5)
    const position = args.position ?? (part instanceof Bar ? 'center' : 'top')
    return {
      key: `label-${i}`,
      // recharts' Label is `recharts-label` unless given a class, which replaces it.
      class: `recharts-text ${args.class ?? 'recharts-label'}`,
      fillOpacity: args.fillOpacity,
      stroke: args.stroke,
      fontSize: args.fontSize,
      items: labelledBoxes(part, drawn, bars).map(({ box, payload, value, fill }) => ({
        text: labelText(args, payload, value),
        ...labelPlacement(box, position, offset),
        fill: args.fill ?? fill ?? LABEL_FILL,
      })),
    }
  })
}

// ---------------------------------------------------------------------------------------------
// Series

export interface DrawnSeries {
  id: string
  type: 'area' | 'bar' | 'line'
  key: string
  name: string
  /** The points, as `x,y` pairs, for its harness. */
  points: string
  areaPath?: string | null
  curvePath?: string | null
  fill?: string
  fillOpacity?: string | number
  stroke?: string
  strokeWidth?: string | number
  strokeDasharray?: string
  /** Each bar's props, as its shape (a `Rectangle`, or the bar's `@shape`) is handed them. */
  bars: RectangleProps[]
  /** A bar series' `@shape`. */
  shape?: ComponentLike<BarShapeSignature>
  dots: DotRender[]
  labels: DrawnLabel[]
}

type Attribute = string | undefined

/**
 * Each bar is the bar's attributes, then its row's (a `fill` in the data) and its Cell's over
 * them, as recharts spreads the row and the cell over the bar's props.
 */
function barProps(part: Bar, drawn: SeriesGeometry): RectangleProps[] {
  const args = part.args
  const cells = part.cells.items
  return drawn.bars.map((bar): RectangleProps => {
    const payload = {
      ...(bar.payload as RectangleProps['payload']),
      ...(cells[bar.index]?.attributes as RectangleProps['payload'] | undefined),
    }
    return {
      x: bar.x,
      y: bar.y,
      width: bar.width,
      height: bar.height,
      radius: args.radius ?? 0,
      fill: ownString(payload, 'fill') ?? args.fill,
      fillOpacity: (payload['fillOpacity'] as Attribute) ?? args.fillOpacity,
      stroke: (payload['stroke'] as Attribute) ?? args.stroke,
      strokeWidth: (payload['strokeWidth'] as Attribute) ?? args.strokeWidth,
      index: bar.index,
      value: bar.value,
      payload,
      dataKey: drawn.settings.dataKey,
      // Without recharts' `activeBar`, which Joinery doesn't have, a bar is never active.
      isActive: false,
    }
  })
}

function drawBar(part: Bar, drawn: SeriesGeometry): Partial<DrawnSeries> {
  const bars = barProps(part, drawn)
  return {
    points: pointList(drawn.bars),
    fill: part.args.fill,
    bars,
    shape: part.args.shape,
    labels: drawLabels(part, drawn, bars),
  }
}

type DotDefaults = Parameters<typeof dotFor>[2]

/** The dot of each point of a series, for its `@dot`. */
function drawDots(
  option: Area['args']['dot'],
  fallback: boolean,
  drawn: SeriesGeometry,
  defaults: DotDefaults,
): DotRender[] {
  return drawnPoints(drawn.points)
    .map(point =>
      dotFor(option, fallback, defaults, {
        ...defaults,
        cx: point.x,
        cy: point.y,
        index: point.index,
        value: point.value,
        payload: point.payload as DotArgs['payload'],
        dataKey: drawn.settings.dataKey,
      }),
    )
    .filter(dot => dot !== null)
}

function drawArea(part: Area, drawn: SeriesGeometry, layout: Layout): Partial<DrawnSeries> {
  const args = part.args
  const labels = drawLabels(part, drawn, [])
  const { type, connectNulls, stroke, strokeWidth, fill, fillOpacity } = withDefaults(args, {
    type: 'linear' as NonNullable<typeof args.type>,
    connectNulls: false,
    stroke: DEFAULT_COLOR,
    strokeWidth: 1 as number | string,
    fill: DEFAULT_COLOR,
    fillOpacity: 0.6 as number | string,
  })
  return {
    labels,
    areaPath: areaPath(drawn.points, drawn.base, type, layout, connectNulls),
    curvePath: linePath(drawn.points, type, layout, connectNulls),
    fill,
    fillOpacity,
    stroke,
    strokeWidth,
    strokeDasharray: args.strokeDasharray,
    dots: drawDots(args.dot, false, drawn, {
      r: 3,
      fill: '#fff',
      stroke,
      strokeWidth: String(strokeWidth),
    }),
  }
}

function drawLine(part: Line, drawn: SeriesGeometry, layout: Layout): Partial<DrawnSeries> {
  const args = part.args
  const labels = drawLabels(part, drawn, [])
  const { type, connectNulls, stroke, strokeWidth, fill } = withDefaults(args, {
    type: 'linear' as NonNullable<typeof args.type>,
    connectNulls: false,
    stroke: DEFAULT_COLOR,
    strokeWidth: 1 as number | string,
    fill: '#fff',
  })
  return {
    labels,
    curvePath: linePath(drawn.points, type, layout, connectNulls),
    stroke,
    strokeWidth,
    strokeDasharray: args.strokeDasharray,
    fill,
    dots: drawDots(args.dot, true, drawn, {
      r: 3,
      fill,
      stroke,
      strokeWidth: String(strokeWidth),
    }),
  }
}

function drawMarks(part: SeriesPart, drawn: SeriesGeometry, layout: Layout): Partial<DrawnSeries> {
  if (part instanceof Bar) return drawBar(part, drawn)
  return part instanceof Area ? drawArea(part, drawn, layout) : drawLine(part, drawn, layout)
}

/** A series as the chart draws it; a hidden one has its points and nothing else. */
export function drawSeries(part: SeriesPart, drawn: SeriesGeometry, layout: Layout): DrawnSeries {
  const settings = drawn.settings
  const key = keyOf(settings.dataKey)
  const base: DrawnSeries = {
    id: settings.id,
    type: part.kind,
    key,
    name: settings.name ?? key,
    points: pointList(drawnPoints(drawn.points)),
    bars: [],
    dots: [],
    labels: [],
  }
  return settings.hide ? base : { ...base, ...drawMarks(part, drawn, layout) }
}

// ---------------------------------------------------------------------------------------------
// The active row

/**
 * Where the tooltip points in a row: at the pointer. Without it (the keyboard, `@defaultIndex`),
 * at the first series' point, as recharts' `getPosition` gives it; a bar has none (recharts' is a
 * no-op), so then the tick at the plot's middle, as recharts falls back.
 */
export function rowCoordinate(options: {
  index: number
  pointer: Point | null
  geometry: CartesianGeometry
  layout: Layout
  size: Size
}): Point | null {
  const { index, pointer, geometry, layout, size } = options
  const tick = geometry.categoryTicks.find(entry => entry.index === index)
  if (!tick) return null
  const horizontal = layout === 'horizontal'
  if (pointer) {
    return horizontal ? { x: tick.coordinate, y: pointer.y } : { x: pointer.x, y: tick.coordinate }
  }
  const first = geometry.series.find(series => !series.settings.hide)
  const point = first?.points[index]
  if (isDrawn(point)) return { x: point.x, y: point.y }
  return horizontal
    ? { x: tick.coordinate, y: (geometry.offset.top + size.height) / 2 }
    : { x: (geometry.offset.left + size.width) / 2, y: tick.coordinate }
}

/** A bar chart's cursor: the band of the active row. */
function bandPath(geometry: CartesianGeometry, layout: Layout, at: Point): string {
  const { offset, bandSize } = geometry
  const half = bandSize / 2
  return layout === 'horizontal'
    ? rectanglePath(at.x - half, offset.top + 0.5, bandSize, offset.height - 1, 0)
    : rectanglePath(offset.left + 0.5, at.y - half, offset.width - 1, bandSize, 0)
}

/** An area or line chart's cursor: a line through the active row. */
function rowPath(geometry: CartesianGeometry, layout: Layout, at: Point): string {
  const { offset } = geometry
  const points =
    layout === 'horizontal'
      ? [
          { x: at.x, y: offset.top },
          { x: at.x, y: offset.top + offset.height },
        ]
      : [
          { x: offset.left, y: at.y },
          { x: offset.left + offset.width, y: at.y },
        ]
  return linePath(points, 'linear', layout) ?? ''
}

/** The tooltip's cursor at a point, as recharts draws it: a band in a bar chart, else a line. */
export function drawCursor(options: {
  cursor: ChartTooltip['args']['cursor']
  geometry: CartesianGeometry
  layout: Layout
  at: Point
  isBand: boolean
}) {
  const { cursor, geometry, layout, at, isBand } = options
  if (cursor === false) return null
  const option = isObject(cursor) ? cursor : {}
  if (isBand) {
    return {
      isRectangle: true,
      isCurve: false,
      d: bandPath(geometry, layout, at),
      fill: option.fill ?? '#ccc',
      stroke: 'none',
      strokeWidth: undefined,
    }
  }
  return {
    isRectangle: false,
    isCurve: true,
    d: rowPath(geometry, layout, at),
    stroke: option.stroke ?? '#ccc',
    strokeWidth: option.strokeWidth ?? 1,
    fill: 'none',
  }
}

/** A series' dot at the active row, for its `@activeDot`; a bar has none. */
export function drawActiveDot(
  part: SeriesPart,
  drawn: SeriesGeometry,
  index: number,
): DotRender | null {
  if (part instanceof Bar || part.args.hide) return null
  const point = drawn.points[index]
  if (!isDrawn(point)) return null
  const args = part.args
  const stroke = args.stroke ?? DEFAULT_COLOR
  const fill = part instanceof Area ? itemColor(stroke, args.fill ?? DEFAULT_COLOR) : stroke
  return dotFor(
    args.activeDot,
    true,
    { r: 4, fill: fill ?? 'none', stroke: '#fff', strokeWidth: '2' },
    {
      cx: point.x,
      cy: point.y,
      r: 4,
      index,
      value: point.value,
      payload: point.payload as DotArgs['payload'],
      dataKey: args.dataKey,
      fill,
      stroke: '#fff',
      strokeWidth: 2,
    },
  )
}

// ---------------------------------------------------------------------------------------------
// Tooltip and legend entries

/** A series' colour in the tooltip and the legend; `areaFill` is an area's without a `@fill`. */
function seriesColor(part: SeriesPart, areaFill?: string): string | undefined {
  const { fill, stroke } = part.args
  if (part instanceof Bar) return fill
  if (part instanceof Line) return stroke ?? DEFAULT_COLOR
  return itemColor(stroke ?? DEFAULT_COLOR, fill ?? areaFill)
}

/** A series' entry in the tooltip. */
function tooltipEntry(
  part: SeriesPart,
  datum: Record<string, unknown>,
  value: unknown,
): TooltipPayloadItem {
  const args = part.args
  return {
    name: args.name ?? keyOf(args.dataKey),
    value,
    dataKey: args.dataKey,
    color: seriesColor(part),
    fill: part instanceof Line ? (args.fill ?? '#fff') : args.fill,
    stroke: args.stroke,
    payload: datum,
    type: args.tooltipType,
    unit: args.unit,
  }
}

/** The tooltip's entries for a row, one per series. */
export function tooltipEntries(
  parts: readonly SeriesPart[],
  datum: Record<string, unknown>,
  filterNull: boolean,
): TooltipPayloadItem[] {
  const items: TooltipPayloadItem[] = []
  for (const part of parts) {
    const args = part.args
    if (args.hide || args.tooltipType === 'none') continue
    const value = valueOf(datum, args.dataKey)
    if (filterNull && (value === null || value === undefined)) continue
    items.push(tooltipEntry(part, datum, value))
  }
  return sortedByName(items)
}

/** The legend's entries, one per series. */
export function legendEntries(parts: readonly SeriesPart[]): LegendPayloadItem[] {
  const items = parts
    .filter(part => part.args.legendType !== 'none')
    .map((part): LegendPayloadItem => {
      const args = part.args
      return {
        value: args.name ?? keyOf(args.dataKey),
        dataKey: args.dataKey,
        color: seriesColor(part, DEFAULT_COLOR),
        type: args.legendType ?? (part instanceof Bar ? 'rect' : 'line'),
        inactive: args.hide ?? false,
      }
    })
  return sortedByValue(items)
}
