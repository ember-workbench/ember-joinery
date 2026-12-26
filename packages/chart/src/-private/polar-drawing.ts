/*
 * What a radar or radial bar chart draws from its layout: the attributes of its grid, axes,
 * series, labels, cursor and dots, and the entries of its tooltip and legend, as recharts gives
 * them.
 */
import type { ComponentLike } from '@glint/template'
import { isObject, isString } from '@sindresorhus/is'
import { valueOf } from './cartesian.ts'
import {
  LABEL_FILL,
  itemColor,
  keyOf,
  ownString,
  pointList,
  sortedByName,
  sortedByValue,
  textOf,
  withDefaults,
  type Point,
} from './chart-shared.ts'
import { isPlainObject } from './dots.ts'
import type { ChartTooltip, DotArgs } from './parts.gts'
import {
  TEXT_DY,
  defaultAngleAxis,
  defaultRadiusAxis,
  gridPolygonPath,
  polarLabelAttrs,
  polarToCartesian,
  polygonPath,
  radialLabelPath,
  rangePolygonPath,
  sectorPath,
  type PolarAxisSettings,
  type PolarGeometry,
  type PolarLayout,
  type PolarPosition,
  type PolarTick,
  type PolarViewBox,
  type RadarGeometry,
  type RadarPoint,
  type RadarSettings,
  type RadialBarGeometry,
  type RadialBarSector,
  type RadialBarSettings,
} from './polar-geometry.ts'
import {
  Radar,
  RadialBar,
  type PolarAngleAxis,
  type PolarAngleAxisTickArgs,
  type PolarGrid,
  type PolarLabelContentSignature,
  type PolarLabelList,
  type PolarRadiusAxis,
  type RadarDotOption,
  type RadiusAxisLabel,
} from './polar-parts.gts'
import type { LegendPayloadItem, TooltipPayloadItem } from '../types.ts'

type Anchor = 'start' | 'middle' | 'end'

interface Segment {
  x1: number
  y1: number
  x2: number
  y2: number
}

function segment(from: Point, to: Point): Segment {
  return { x1: from.x, y1: from.y, x2: to.x, y2: to.y }
}

// ---------------------------------------------------------------------------------------------
// Settings

/** An axis's settings: its part's arguments over recharts' defaults. */
export function axisSettingsOf(
  part: PolarAngleAxis | PolarRadiusAxis | undefined,
  axis: 'angle' | 'radius',
): PolarAxisSettings {
  const settings = axis === 'angle' ? defaultAngleAxis() : defaultRadiusAxis()
  if (!part) return settings
  const args = part.args
  return {
    ...settings,
    dataKey: args.dataKey,
    type: args.type ?? 'auto',
    domain: args.domain,
    allowDecimals: args.allowDecimals ?? settings.allowDecimals,
    // A PolarAngleAxis has no tick count unless given; a PolarRadiusAxis aims for 5.
    tickCount: args.tickCount ?? settings.tickCount,
    ticks: args.ticks,
    reversed: args.reversed ?? false,
    scale: args.scale ?? 'auto',
  }
}

let seriesIds = 0
const ids = new WeakMap<object, string>()
function seriesId(part: object): string {
  let id = ids.get(part)
  if (!id) ids.set(part, (id = `polar-series-${++seriesIds}`))
  return id
}

export function radarSettingsOf(part: Radar): RadarSettings {
  return { id: seriesId(part), dataKey: part.args.dataKey, hide: part.args.hide ?? false }
}

export function radialBarSettingsOf(part: RadialBar): RadialBarSettings {
  const args = part.args
  return {
    id: seriesId(part),
    dataKey: args.dataKey,
    stackId: args.stackId,
    hide: args.hide ?? false,
    minPointSize: args.minPointSize ?? 0,
    barSize: args.barSize,
    maxBarSize: args.maxBarSize,
  }
}

// ---------------------------------------------------------------------------------------------
// Grid

/** The spokes of the grid, from the inner to the outer radius at each angle. */
function gridSpokes(viewBox: PolarViewBox, angles: readonly number[]) {
  const { cx, cy, innerRadius, outerRadius } = viewBox
  return angles.map(angle => ({
    angle,
    ...segment(
      polarToCartesian(cx, cy, innerRadius, angle),
      polarToCartesian(cx, cy, outerRadius, angle),
    ),
  }))
}

/** The largest ring, where the grid has a `@fill`. */
function gridBackground(
  fill: string | undefined,
  radii: readonly number[],
  ringAt: (radius: number) => string,
) {
  if (!fill || fill === 'none') return null
  const radius = Math.max(...radii)
  return { fill, radius, d: ringAt(radius) }
}

export function drawGrid(part: PolarGrid, geometry: PolarGeometry) {
  const { viewBox } = geometry
  const { cx, cy } = viewBox
  if (viewBox.outerRadius <= 0) return null
  const args = part.args
  const angles = args.polarAngles ?? geometry.angleAxis.ticks.map(tick => tick.coordinate)
  const radii = args.polarRadius ?? geometry.radiusAxis.ticks.map(tick => tick.coordinate)
  if (!radii.length) return null
  const ringAt = (radius: number) => gridPolygonPath(radius, cx, cy, angles)
  const circle = args.gridType === 'circle'
  return {
    gridType: circle ? 'circle' : 'polygon',
    circle,
    cx,
    cy,
    stroke: args.stroke ?? '#ccc',
    strokeWidth: args.strokeWidth,
    strokeDasharray: args.strokeDasharray,
    fill: args.fill,
    fillOpacity: args.fillOpacity,
    class: args.class,
    background: gridBackground(args.fill, radii, ringAt),
    rings: radii.map(radius => ({ radius, d: ringAt(radius) })),
    spokes: args.radialLines === false ? [] : gridSpokes(viewBox, angles),
  }
}

export type DrawnPolarGrid = NonNullable<ReturnType<typeof drawGrid>>

// ---------------------------------------------------------------------------------------------
// Angle axis

const EPS = 1e-5
const COS_45 = Math.cos(45 * (Math.PI / 180))

/** The anchor of a label beside the ring: it runs away from the ring, or into it. */
function anchorAcross(cos: number, isOuter: boolean): Anchor {
  if (Math.abs(cos) <= EPS || Number.isNaN(cos)) return 'middle'
  return cos > EPS === isOuter ? 'start' : 'end'
}

/** The anchor of a label over or under the ring. */
function anchorAlong(cos: number, sin: number): Anchor {
  if (!(Math.abs(cos) <= COS_45)) return 'middle'
  return sin > 0 ? 'start' : 'end'
}

/** A tick of the angle axis: its mark, and where its label goes, past the mark. */
function drawAngleTick(
  args: PolarAngleAxis['args'],
  viewBox: PolarViewBox,
  entry: PolarTick,
  index: number,
) {
  const { cx, cy, outerRadius: radius } = viewBox
  const isOuter = (args.orientation ?? 'outer') === 'outer'
  const tickSize = args.tickSize || 8
  const start = polarToCartesian(cx, cy, radius, entry.coordinate)
  const end = polarToCartesian(cx, cy, radius + (isOuter ? 1 : -1) * tickSize, entry.coordinate)
  const cos = Math.cos((-entry.coordinate * Math.PI) / 180)
  const sin = Math.sin((-entry.coordinate * Math.PI) / 180)
  const verticalAnchor = anchorAlong(cos, sin)
  const text = textOf(
    args.tickFormatter ? args.tickFormatter(entry.value as never, index) : entry.value,
  )
  return {
    line: (args.tickLine ?? true) ? segment(start, end) : null,
    text,
    dy: TEXT_DY[verticalAnchor],
    args: {
      x: end.x,
      y: end.y,
      textAnchor: anchorAcross(cos, isOuter),
      verticalAnchor,
      index,
      payload: entry,
      value: text,
      fill: args.stroke,
      stroke: 'none',
      cx,
      cy,
      radius,
    } satisfies PolarAngleAxisTickArgs,
  }
}

export type DrawnAngleTick = ReturnType<typeof drawAngleTick>

/** The angle axis's line: a circle, or a polygon through the ticks. */
function angleAxisLine(
  args: PolarAngleAxis['args'],
  { cx, cy, outerRadius: r }: PolarViewBox,
  ticks: readonly PolarTick[],
) {
  if (!(args.axisLine ?? true)) return null
  if (args.axisLineType === 'circle') return { circle: true, cx, cy, r, d: null }
  const corners = ticks.map(tick => polarToCartesian(cx, cy, r, tick.coordinate))
  return { circle: false, d: polygonPath(corners) }
}

export function drawAngleAxis(part: PolarAngleAxis, geometry: PolarGeometry) {
  const { angleAxisTicks: ticks, viewBox } = geometry
  const args = part.args
  if (args.hide || !ticks.length) return null
  const tick = args.tick ?? true
  const tickComponent =
    tick === true || tick === false
      ? undefined
      : (tick as ComponentLike<{ Args: PolarAngleAxisTickArgs; Element: SVGElement }>)
  return {
    class: args.class,
    stroke: args.stroke,
    labelFill: args.stroke ?? LABEL_FILL,
    showLabels: tick !== false,
    tickComponent,
    line: angleAxisLine(args, viewBox, ticks),
    ticks: ticks.map((entry, index) => drawAngleTick(args, viewBox, entry, index)),
  }
}

export type DrawnAngleAxis = NonNullable<ReturnType<typeof drawAngleAxis>>

// ---------------------------------------------------------------------------------------------
// Labels

let labelIds = 0

/** Where recharts draws a label along the arc of its ring. */
function isAlongArc(
  position: PolarPosition,
): position is Extract<PolarPosition, 'insideStart' | 'insideEnd' | 'end'> {
  return position === 'insideStart' || position === 'insideEnd' || position === 'end'
}

interface PolarPlacement {
  /** A label along its bar: the arc its `<textPath>` follows. */
  arc?: { id: string; d: string }
  x?: number
  y?: number
  anchor?: Anchor
  dy?: string
}

/** Where a label sits against a ring: along its arc, or at a point. `id` starts the arc's id. */
function placeLabel(
  ring: PolarViewBox | RadialBarSector,
  position: PolarPosition,
  offset: number,
  id: string,
): PolarPlacement {
  if (isAlongArc(position)) {
    return { arc: { id: `${id}-${++labelIds}`, d: radialLabelPath(ring, position, offset) } }
  }
  const { x, y, textAnchor, dy } = polarLabelAttrs(ring, offset, position)
  return { x, y, anchor: textAnchor, dy }
}

// ---------------------------------------------------------------------------------------------
// Radius axis

function radiusAnchor(orientation: 'left' | 'right' | 'middle'): Anchor {
  if (orientation === 'left') return 'end'
  return orientation === 'right' ? 'start' : 'middle'
}

function radiusTicks(
  args: PolarRadiusAxis['args'],
  { cx, cy }: PolarViewBox,
  angle: number,
  ticks: readonly PolarTick[],
) {
  if (args.tick === false) return []
  return ticks.map((entry, index) => {
    const { x, y } = polarToCartesian(cx, cy, entry.coordinate, angle)
    return {
      x,
      y,
      transform: `rotate(${90 - angle}, ${x}, ${y})`,
      text: textOf(
        args.tickFormatter ? args.tickFormatter(entry.value as never, index) : entry.value,
      ),
    }
  })
}

/** A `Label` of the radius axis: the caller's component, or a text against the axis's ring. */
function drawAxisLabel({ args }: RadiusAxisLabel, viewBox: PolarViewBox, chartId: string) {
  const position: PolarPosition = args.position ?? 'middle'
  const offset = args.offset ?? 5
  return {
    viewBox,
    value: args.value,
    offset,
    position,
    content: args.content as ComponentLike<PolarLabelContentSignature> | undefined,
    text: textOf(args.value),
    fill: args.fill ?? LABEL_FILL,
    fontSize: args.fontSize,
    class: args.class,
    ...placeLabel(viewBox, position, offset, `${chartId}-axis-label`),
  }
}

export type DrawnAxisLabel = ReturnType<typeof drawAxisLabel>

/** The ring a Label of the radius axis sits in: recharts' radius axis view box. */
function radiusAxisBox(
  { cx, cy }: PolarViewBox,
  angle: number,
  coordinates: readonly number[],
): PolarViewBox {
  const radii = coordinates.map(coordinate => coordinate || 0)
  return {
    cx,
    cy,
    startAngle: angle,
    endAngle: angle,
    innerRadius: Math.min(...radii),
    outerRadius: Math.max(...radii),
    clockWise: false,
  }
}

export function drawRadiusAxis(part: PolarRadiusAxis, geometry: PolarGeometry, chartId: string) {
  const ticks = geometry.radiusAxis.ticks
  const args = part.args
  if (args.hide || !ticks.length) return null
  const { cx, cy } = geometry.viewBox
  const angle = args.angle ?? 0
  const coordinates = ticks.map(entry => entry.coordinate)
  const start = polarToCartesian(cx, cy, Math.min(...coordinates), angle)
  const end = polarToCartesian(cx, cy, Math.max(...coordinates), angle)
  const viewBox = radiusAxisBox(geometry.viewBox, angle, coordinates)
  return {
    class: args.class,
    stroke: args.stroke ?? '#ccc',
    textAnchor: radiusAnchor(args.orientation ?? 'right'),
    line: (args.axisLine ?? true) ? segment(start, end) : null,
    ticks: radiusTicks(args, viewBox, angle, ticks),
    labels: part.labels.items.map(label => drawAxisLabel(label, viewBox, chartId)),
  }
}

export type DrawnRadiusAxis = NonNullable<ReturnType<typeof drawRadiusAxis>>

// ---------------------------------------------------------------------------------------------
// Radars

export interface DrawnPolarDot {
  component?: ComponentLike<{ Args: DotArgs; Element: Element }>
  args: DotArgs
  attrs: {
    r?: number
    fill?: string
    fillOpacity?: string | number
    stroke?: string
    strokeWidth?: string | number
    class: string
  }
}

type DotAttributes = Omit<DrawnPolarDot['attrs'], 'class'>

/** The dots' own attributes over the series'. */
function ownDotAttributes(
  own: DotAttributes & { class?: string },
  base: DotAttributes,
  className: string,
): DrawnPolarDot['attrs'] {
  return {
    r: own.r ?? base.r,
    fill: own.fill ?? base.fill,
    fillOpacity: own.fillOpacity ?? base.fillOpacity,
    stroke: own.stroke ?? base.stroke,
    strokeWidth: own.strokeWidth ?? base.strokeWidth,
    class: [className, own.class].filter(Boolean).join(' '),
  }
}

/** The dots at some of a radar's points. */
function drawDots(options: {
  dot: RadarDotOption
  base: DotAttributes
  className: string
  points: readonly RadarPoint[]
  dataKey: DotArgs['dataKey']
}): DrawnPolarDot[] {
  const { dot, base, className, points, dataKey } = options
  if (dot === false) return []
  return points.map(point => {
    const args: DotArgs = {
      cx: point.x,
      cy: point.y,
      r: base.r ?? 3,
      index: point.index,
      value: point.value,
      payload: point.payload as DotArgs['payload'],
      dataKey,
      stroke: base.stroke,
      strokeWidth: base.strokeWidth,
      fill: base.fill,
    }
    const plain = { args, attrs: { ...base, class: className } }
    if (dot === true) return plain
    if (isPlainObject(dot)) {
      const attrs = ownDotAttributes(dot, base, className)
      return { args: { ...args, r: attrs.r ?? 3 }, attrs }
    }
    return { ...plain, component: dot as DrawnPolarDot['component'] }
  })
}

export interface DrawnRadar {
  key: string
  class: string
  points: string
  d: string | null
  /** A range radar (values `[low, high]`): the ring between its outlines, and each outline. */
  range: { area: string; outer: string | null; inner: string | null } | null
  fill?: string
  fillOpacity?: string | number
  stroke?: string
  strokeWidth?: string | number
  dots: DrawnPolarDot[]
}

/** A range radar's ring, with an outline on each side where the radar has a stroke. */
function radarRange(drawn: RadarGeometry, stroke: string | undefined, connectNulls: boolean) {
  const { points, baseLinePoints } = drawn
  const hasOutline = stroke && stroke !== 'none'
  return {
    area: rangePolygonPath(points, baseLinePoints, connectNulls),
    outer: hasOutline ? polygonPath(points, connectNulls) : null,
    inner: hasOutline ? polygonPath(baseLinePoints, connectNulls) : null,
  }
}

export function drawRadar(part: Radar, drawn: RadarGeometry): DrawnRadar {
  const args = part.args
  const { points, isRange } = drawn
  const { dataKey, fill, fillOpacity, stroke, strokeWidth } = args
  const connectNulls = args.connectNulls ?? false
  return {
    key: keyOf(dataKey),
    class: args.class ?? '',
    points: pointList(points),
    d: isRange ? null : polygonPath(points, connectNulls),
    range: isRange ? radarRange(drawn, stroke, connectNulls) : null,
    fill,
    fillOpacity,
    stroke,
    strokeWidth,
    dots: drawDots({
      dot: args.dot ?? false,
      base: { r: 3, fill, fillOpacity, stroke, strokeWidth },
      className: 'recharts-dot recharts-radar-dot',
      points,
      dataKey,
    }),
  }
}

/** A radar's dot at a row, for its `@activeDot`. */
export function drawActiveDots(part: Radar, drawn: RadarGeometry, index: number): DrawnPolarDot[] {
  const args = part.args
  const point = drawn.points[index]
  if (args.hide || !point) return []
  const fill = itemColor(args.stroke, args.fill) ?? 'none'
  return drawDots({
    dot: args.activeDot ?? true,
    base: { r: 4, fill, stroke: '#fff', strokeWidth: 2 },
    className: 'recharts-dot',
    points: [point],
    dataKey: args.dataKey,
  })
}

// ---------------------------------------------------------------------------------------------
// Radial bars

interface DrawnSector {
  d: string | null
  fill?: string
  fillOpacity?: string | number
  stroke?: string
  strokeWidth?: string | number
  index: number
  value: string
}

interface DrawnLabelItem extends PolarPlacement {
  text: string
  fill?: string
}

export interface DrawnPolarLabelList {
  key: string
  class: string
  fontSize?: string | number
  items: DrawnLabelItem[]
}

export interface DrawnRadialBar {
  key: string
  class: string
  points: string
  hasBackground: boolean
  background: { d: string | null; fill: string; class: string }[]
  sectors: DrawnSector[]
  labels: DrawnPolarLabelList[]
}

const CORNER_DEFAULTS = {
  cornerRadius: 0 as number | string,
  forceCornerRadius: false,
  cornerIsExternal: false,
}

/** The middle of a bar. */
function middleOf(sector: RadialBarSector): Point {
  return polarToCartesian(
    sector.cx,
    sector.cy,
    (sector.innerRadius + sector.outerRadius) / 2,
    (sector.startAngle + sector.endAngle) / 2,
  )
}

/** recharts spreads the row over the sector, so a row's `fill` wins over the bar's. */
function sectorFill(part: RadialBar, sector: RadialBarSector): string | undefined {
  return ownString(sector.payload, 'fill') ?? part.args.fill
}

/** The track behind each bar, for the series' `@background`. */
function drawBackground(
  background: RadialBar['args']['background'],
  sectors: readonly RadialBarSector[],
  corners: typeof CORNER_DEFAULTS,
): DrawnRadialBar['background'] {
  if (background === false) return []
  const own = isPlainObject(background) ? background : {}
  return sectors
    .filter(sector => sector.background)
    .map(sector => ({
      d: sectorPath({ ...sector.background!, ...corners }),
      fill: own.fill ?? '#eee',
      class: own.class ?? '',
    }))
}

/** A bar's value for its label: of a stacked bar's `[from, to]`, where it ends. */
function endValue(value: unknown): unknown {
  return Array.isArray(value) ? (value[value.length - 1] as unknown) : value
}

function labelText(args: PolarLabelList['args'], sector: RadialBarSector): string {
  const raw =
    args.dataKey !== undefined ? valueOf(sector.payload, args.dataKey) : endValue(sector.value)
  return textOf(args.formatter ? args.formatter(raw as never) : raw)
}

/** A `LabelList` of a radial bar: a label on each bar. */
function drawLabelList(
  part: RadialBar,
  list: { args: PolarLabelList['args']; index: number },
  sectors: readonly RadialBarSector[],
  chartId: string,
): DrawnPolarLabelList {
  const { args, index } = list
  const position = args.position ?? 'middle'
  const offset = args.offset ?? 5
  return {
    key: `label-${index}`,
    class: args.class ?? '',
    fontSize: args.fontSize,
    items: sectors.map(sector => ({
      text: labelText(args, sector),
      fill: args.fill ?? sectorFill(part, sector),
      ...placeLabel(sector, position, offset, `${chartId}-radial-line`),
    })),
  }
}

export function drawRadialBar(
  part: RadialBar,
  { sectors }: RadialBarGeometry,
  chartId: string,
): DrawnRadialBar {
  const args = part.args
  const corners = withDefaults(args, CORNER_DEFAULTS)
  const background = args.background ?? false
  return {
    key: keyOf(args.dataKey),
    class: args.class ?? '',
    points: pointList(sectors.map(middleOf)),
    hasBackground: background !== false,
    background: drawBackground(background, sectors, corners),
    sectors: sectors.map(sector => ({
      d: sectorPath({ ...sector, ...corners }),
      fill: sectorFill(part, sector),
      fillOpacity: args.fillOpacity,
      stroke: args.stroke,
      strokeWidth: args.strokeWidth,
      index: sector.index,
      value: Array.isArray(sector.value) ? sector.value.join(',') : textOf(sector.value),
    })),
    labels: part.labels.items.map((label, index) =>
      drawLabelList(part, { args: label.args, index }, sectors, chartId),
    ),
  }
}

// ---------------------------------------------------------------------------------------------
// The active row

/**
 * A row's point without the pointer (the keyboard, `@defaultIndex`): the first shown series'
 * point, or the middle of its bar. `isShown` tells whether the series at an index is shown.
 */
export function seriesPoint(
  geometry: PolarGeometry,
  index: number,
  isShown: { radar: (i: number) => boolean; radialBar: (i: number) => boolean },
): Point | null {
  const radar = geometry.radars.find((_, i) => isShown.radar(i))
  const point = radar?.points[index]
  if (point) return { x: point.x, y: point.y }
  const bar = geometry.radialBars.find((_, i) => isShown.radialBar(i))
  const sector = bar?.sectors.find(entry => entry.index === index)
  return sector ? middleOf(sector) : null
}

/** A row's point at a radius and an angle: on its spoke (a radar), or on its ring. */
export function rowPoint(
  viewBox: PolarViewBox,
  layout: PolarLayout,
  tick: PolarTick,
  at: { radius: number; angle: number },
): Point {
  const { cx, cy } = viewBox
  return layout === 'centric'
    ? polarToCartesian(cx, cy, at.radius, tick.coordinate)
    : polarToCartesian(cx, cy, tick.coordinate, at.angle)
}

/**
 * The cursor: a radar's spoke at the active row, or a radial bar chart's ring through the active
 * bar, as recharts draws them.
 */
export function drawCursor(
  cursor: ChartTooltip['args']['cursor'],
  viewBox: PolarViewBox,
  layout: PolarLayout,
  tick: PolarTick,
) {
  if (cursor === false) return null
  const option = isObject(cursor) ? cursor : {}
  const { cx, cy, innerRadius, outerRadius, startAngle, endAngle } = viewBox
  const look = { stroke: option.stroke ?? '#ccc', strokeWidth: option.strokeWidth ?? 1 }
  if (layout === 'centric') {
    const inner = polarToCartesian(cx, cy, innerRadius, tick.coordinate)
    const outer = polarToCartesian(cx, cy, outerRadius, tick.coordinate)
    return {
      ...look,
      class: 'recharts-curve',
      d: `M${inner.x},${inner.y}L${outer.x},${outer.y}`,
    }
  }
  const radius = tick.coordinate
  return {
    ...look,
    class: 'recharts-sector',
    d: sectorPath({ cx, cy, innerRadius: radius, outerRadius: radius, startAngle, endAngle }),
  }
}

// ---------------------------------------------------------------------------------------------
// Tooltip and legend entries

/** A radar's colour is its stroke, else its fill; a radial bar's, its fill. */
function seriesColor(part: Radar | RadialBar): string | undefined {
  const { stroke, fill } = part.args
  return part instanceof Radar ? itemColor(stroke, fill) : fill
}

/** A series' entry in the tooltip. */
function tooltipEntry(
  part: Radar | RadialBar,
  row: Record<string, unknown>,
  value: unknown,
): TooltipPayloadItem {
  const args = part.args
  return {
    name: args.name ?? keyOf(args.dataKey),
    value,
    dataKey: args.dataKey,
    color: seriesColor(part),
    fill: args.fill,
    stroke: args.stroke,
    payload: row,
    type: args.tooltipType,
  }
}

/** The tooltip's entries for a row, one per series. */
export function tooltipEntries(
  parts: readonly (Radar | RadialBar)[],
  row: Record<string, unknown>,
  filterNull: boolean,
): TooltipPayloadItem[] {
  const items: TooltipPayloadItem[] = []
  for (const part of parts) {
    const args = part.args
    if (args.hide || args.tooltipType === 'none') continue
    const value = valueOf(row, args.dataKey)
    if (filterNull && (value === null || value === undefined)) continue
    items.push(tooltipEntry(part, row, value))
  }
  return sortedByName(items)
}

/** A radial bar chart's legend names each row, as recharts' does. */
function rowLegendEntries(
  args: RadialBar['args'],
  data: readonly Record<string, unknown>[],
): LegendPayloadItem[] {
  return data.map(row => ({
    value: textOf(row['name']),
    dataKey: args.dataKey,
    color: isString(row['fill']) ? row['fill'] : args.fill,
    type: args.legendType ?? 'rect',
    payload: row,
  }))
}

/** The legend's entries: one per radar, and one per row of a radial bar. */
export function legendEntries(
  parts: readonly (Radar | RadialBar)[],
  data: readonly unknown[],
): LegendPayloadItem[] {
  const items = parts
    .filter(part => part.args.legendType !== 'none')
    .flatMap((part): LegendPayloadItem[] => {
      const args = part.args
      if (part instanceof RadialBar) {
        return rowLegendEntries(part.args, data as readonly Record<string, unknown>[])
      }
      return [
        {
          value: args.name ?? keyOf(args.dataKey),
          dataKey: args.dataKey,
          color: seriesColor(part),
          type: args.legendType ?? 'rect',
          inactive: args.hide ?? false,
        },
      ]
    })
  return sortedByValue(items)
}
