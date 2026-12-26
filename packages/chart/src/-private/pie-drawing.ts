/*
 * What a pie chart draws from its layout: its sectors' props, their labels, its label lists and
 * its own labels, as recharts gives them.
 */
import { isString } from '@sindresorhus/is'
import type { ComponentLike } from '@glint/template'
import { valueOf, type Box } from './cartesian.ts'
import {
  LABEL_FILL,
  keyOf,
  num,
  ownString,
  pointList,
  textOf,
  withDefaults,
} from './chart-shared.ts'
import type {
  Label,
  LabelContentSignature,
  LabelList,
  Pie,
  PieLabelProps,
  PieLabelSignature,
  PieShapeSignature,
  SectorProps,
} from './parts.gts'
import { linePath } from './paths.ts'
import {
  PIE_DEFAULTS,
  drawnSectorAngles,
  pieLabelPlacement,
  pieSectors,
  polarLabelPlacement,
  type PieSector,
  type PieSettings,
  type PolarLabelPosition,
  type PolarViewBox,
} from './polar.ts'
import type { LegendPayloadItem } from '../types.ts'

/** A pie, laid out. */
export interface PieGeometry {
  part: Pie
  key: string
  sectors: PieSector[]
}

export interface DrawnPie {
  index: number
  part: Pie
  key: string
  /** Each sector's tooltip point, as `x,y` pairs, for its harness. */
  points: string
  /** Each sector's props, as its shape is handed them (without `isActive`). */
  sectors: SectorProps[]
  shape?: ComponentLike<PieShapeSignature>
  /** The labels past the sectors' edges (`@label`). */
  labels: DrawnPieLabel[]
  /** Its `LabelList`s. */
  labelLists: DrawnPieLabelList[]
  /** Its `Label`s that draw themselves (`@content`), inside the pie. */
  contents: DrawnContent[]
  /** Its `Label`s with a `@value`, drawn as text. */
  texts: DrawnText[]
}

interface DrawnContent {
  component: ComponentLike<LabelContentSignature>
  value: unknown
  offset: number
  position: PolarLabelPosition
}

export interface DrawnPieLabel {
  props: PieLabelProps
  index: number
  component?: ComponentLike<PieLabelSignature>
  line?: { d: string; stroke: string; strokeWidth?: number | string }
  text: string
}

export interface DrawnText {
  x: number
  y: number
  anchor: string
  dy: string
  text: string
  fill: string
  class: string
  fontSize?: number | string
}

export interface DrawnPieLabelList {
  key: string
  class: string
  fillOpacity?: number | string
  stroke?: string
  fontSize?: number | string
  offset: number
  items: DrawnText[]
}

/** The arguments a pie is laid out with, and recharts' defaults. */
const LAYOUT_DEFAULTS: Omit<Required<PieSettings>, 'name' | 'cornerRadius' | 'maxRadius'> = {
  dataKey: PIE_DEFAULTS.dataKey,
  nameKey: PIE_DEFAULTS.nameKey,
  cx: PIE_DEFAULTS.cx,
  cy: PIE_DEFAULTS.cy,
  innerRadius: PIE_DEFAULTS.innerRadius,
  outerRadius: PIE_DEFAULTS.outerRadius,
  startAngle: PIE_DEFAULTS.startAngle,
  endAngle: PIE_DEFAULTS.endAngle,
  paddingAngle: PIE_DEFAULTS.paddingAngle,
  minAngle: PIE_DEFAULTS.minAngle,
  fill: PIE_DEFAULTS.fill,
}

/** Lays a pie out in the plot area. */
export function layOutPie(part: Pie, data: readonly unknown[], plot: Box): PieGeometry {
  const { args } = part
  const settings = {
    ...withDefaults(args, LAYOUT_DEFAULTS),
    name: args.name,
    cornerRadius: args.cornerRadius,
  }
  const cells = part.cells.items.map(cell => cell.attributes)
  return {
    part,
    key: keyOf(settings.dataKey),
    sectors: pieSectors(settings, data, cells, plot) ?? [],
  }
}

type Attribute = string | undefined

/** Each sector's props. A row's attributes (and its Cell's) win over the pie's, as in recharts. */
function sectorPropsOf(part: Pie, sectors: PieSector[]): SectorProps[] {
  const args = part.args
  const dataKey = args.dataKey ?? PIE_DEFAULTS.dataKey
  const stroke = args.stroke ?? PIE_DEFAULTS.stroke
  const drawn = drawnSectorAngles(sectors)
  return sectors.map((sector, i): SectorProps => {
    const { payload } = sector
    return {
      cx: sector.cx,
      cy: sector.cy,
      innerRadius: sector.innerRadius,
      outerRadius: sector.outerRadius,
      startAngle: drawn[i]!.startAngle,
      endAngle: drawn[i]!.endAngle,
      midAngle: sector.midAngle,
      cornerRadius: sector.cornerRadius,
      fill: sector.fill,
      fillOpacity: (payload['fillOpacity'] as Attribute) ?? args.fillOpacity,
      stroke: (payload['stroke'] as Attribute) ?? stroke,
      strokeWidth: (payload['strokeWidth'] as Attribute) ?? args.strokeWidth,
      index: sector.index,
      value: sector.value,
      name: sector.name,
      percent: sector.percent,
      payload: payload as SectorProps['payload'],
      dataKey,
      isActive: false,
    }
  })
}

/** The label past each sector's edge, for the pie's `@label`. */
function drawSectorLabels(part: Pie, sectors: PieSector[], props: SectorProps[]): DrawnPieLabel[] {
  const { label, labelLine, strokeWidth, dataKey } = part.args
  if (!label) return []
  return sectors.map((sector, i) => {
    const { x, y, textAnchor, line } = pieLabelPlacement(sector)
    const { isActive: _, ...sectorProps } = props[i]!
    return {
      index: i,
      component: label === true ? undefined : label,
      props: { ...sectorProps, stroke: 'none', x, y, textAnchor },
      line:
        labelLine === false
          ? undefined
          : { d: linePath(line, 'linear', 'horizontal') ?? '', stroke: sector.fill, strokeWidth },
      text: textOf(
        valueOf({ ...sector.payload, value: sector.value }, dataKey ?? PIE_DEFAULTS.dataKey),
      ),
    }
  })
}

/** recharts' Label is `recharts-label` unless given a class, which replaces it. */
function labelClass(args: { class?: string }): string {
  return `recharts-text ${args.class ?? 'recharts-label'}`
}

function placed(
  box: PolarViewBox | PieSector,
  offset: number,
  position: PolarLabelPosition,
): Pick<DrawnText, 'x' | 'y' | 'anchor' | 'dy'> {
  const { x, y, textAnchor, dy } = polarLabelPlacement(box, offset, position)
  return { x, y, anchor: textAnchor, dy }
}

function listText(args: LabelList['args'], sector: PieSector): string {
  const raw = args.dataKey !== undefined ? valueOf(sector.payload, args.dataKey) : sector.value
  return textOf(args.formatter ? args.formatter(raw as never) : raw)
}

/** A `LabelList` of the pie: a label on each sector. */
function drawLabelList(list: LabelList, i: number, sectors: PieSector[]): DrawnPieLabelList {
  const args = list.args
  const offset = num(args.offset, 5)
  const position = (args.position ?? 'middle') as PolarLabelPosition
  return {
    key: `label-${i}`,
    class: labelClass(args),
    fillOpacity: args.fillOpacity,
    stroke: args.stroke,
    fontSize: args.fontSize,
    offset,
    items: sectors.map(sector => ({
      text: listText(args, sector),
      ...placed(sector, offset, position),
      fill: args.fill ?? sector.fill,
      class: '',
    })),
  }
}

/** The pie's own `Label`s: those that draw themselves, and those with a text. */
function drawOwnLabels(
  labels: readonly Label[],
  viewBox: PolarViewBox | null,
): Pick<DrawnPie, 'contents' | 'texts'> {
  const contents: DrawnContent[] = []
  const texts: DrawnText[] = []
  for (const { args } of labels) {
    const { content, value } = args
    const offset = num(args.offset, 5)
    const position = args.position ?? 'middle'
    if (content) {
      contents.push({ component: content, value, offset, position })
    } else if (viewBox && value !== undefined && value !== null) {
      texts.push({
        ...placed(viewBox, offset, position),
        text: textOf(value),
        fill: args.fill ?? LABEL_FILL,
        class: labelClass(args),
        fontSize: args.fontSize,
      })
    }
  }
  return { contents, texts }
}

/** A pie as the chart draws it. */
export function drawPie(
  { part, key, sectors }: PieGeometry,
  index: number,
  viewBox: PolarViewBox | null,
): DrawnPie {
  const props = sectorPropsOf(part, sectors)
  return {
    index,
    part,
    key,
    points: pointList(sectors.map(sector => sector.tooltipPosition)),
    sectors: props,
    shape: part.args.shape,
    labels: drawSectorLabels(part, sectors, props),
    labelLists: part.labels.items.map((list, i) => drawLabelList(list, i, sectors)),
    ...drawOwnLabels(part.textLabels.items, viewBox),
  }
}

function legendName(part: Pie, row: Record<string, unknown>): string {
  const { nameKey, dataKey, name: pieName } = part.args
  const name = valueOf(row, nameKey ?? PIE_DEFAULTS.nameKey) ?? pieName
  if (name) return String(name)
  const key = dataKey ?? PIE_DEFAULTS.dataKey
  return isString(key) ? key : ''
}

/** A legend entry for each row of a pie, as recharts' `selectPieLegend` makes them. */
export function pieLegendEntries(part: Pie, data: readonly unknown[]): LegendPayloadItem[] {
  const { args } = part
  const cells = part.cells.items
  return data.map((datum, i) => {
    const row = (datum ?? {}) as Record<string, unknown>
    return {
      value: legendName(part, row),
      color: cells[i]?.args.fill ?? ownString(row, 'fill') ?? args.fill ?? PIE_DEFAULTS.fill,
      payload: row,
      type: args.legendType ?? 'rect',
      inactive: args.hide ?? false,
    }
  })
}
