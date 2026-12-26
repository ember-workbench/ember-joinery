/*
 * The chart behind RadarChart and RadialBarChart: recharts' PolarChart, as declarative Glimmer
 * SVG. It measures its box (as recharts' ResponsiveContainer does), collects the parts its block
 * registers, lays them out with ./polar-geometry.ts, and draws them in recharts' layers and with
 * recharts' class names, so shadcn's chart CSS styles them as it styles recharts.
 *
 * recharts is MIT licensed; its notice is in NOTICE, and the build keeps it in the module that
 * ships this (see rollup.config.mjs).
 */
import type { TOC } from '@ember/component/template-only'
import { cached, tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import type { WithBoundArgs } from '@glint/template'
import type { Margin, StackOffset } from './cartesian.ts'
import { ChartBase, pointerIn } from './chart-base.ts'
import { ChartFrame, LegendBox, PlotClip, ResponsiveBox, RowTooltip } from './chart-frame.gts'
import { round, withDefaults, type Point } from './chart-shared.ts'
import { ChartLegend, ChartTooltip, type ChartPart } from './parts.gts'
import {
  axisSettingsOf,
  drawActiveDots,
  drawAngleAxis,
  drawCursor,
  drawGrid,
  drawRadar,
  drawRadialBar,
  drawRadiusAxis,
  legendEntries,
  radarSettingsOf,
  radialBarSettingsOf,
  rowPoint,
  seriesPoint,
  tooltipEntries,
  type DrawnAngleAxis,
  type DrawnPolarDot,
  type DrawnPolarGrid,
  type DrawnPolarLabelList,
  type DrawnRadar,
  type DrawnRadialBar,
  type DrawnRadiusAxis,
} from './polar-drawing.ts'
import {
  activeTickIndex,
  inRangeOfSector,
  polarGeometry,
  type PolarChartName,
  type PolarGeometry,
  type PolarLayout,
  type PolarTick,
  type PolarViewBox,
} from './polar-geometry.ts'
import {
  ActiveRadarDot,
  AngleAxisMark,
  BarLabels,
  PolarCursor,
  PolarGridMark,
  RadarDots,
  RadarMark,
  RadialBarBackground,
  RadialBarMark,
  RadiusAxisMark,
} from './polar-marks.gts'
import {
  PolarAngleAxis,
  PolarGrid,
  PolarRadiusAxis,
  Radar,
  RadialBar,
  type PolarPart,
  type PolarRegistrar,
} from './polar-parts.gts'
import type { ChartConfig, LegendPayloadItem, TooltipPayloadItem } from '../types.ts'

/** What a polar chart yields: its parts, each a component bound to the chart. */
export interface PolarChartParts {
  /** The grid behind the chart: recharts' `PolarGrid`. */
  PolarGrid: WithBoundArgs<typeof PolarGrid, 'chart'>
  /** The axis round the chart: recharts' `PolarAngleAxis`. */
  PolarAngleAxis: WithBoundArgs<typeof PolarAngleAxis, 'chart'>
  /** The axis out from its centre: recharts' `PolarRadiusAxis`. */
  PolarRadiusAxis: WithBoundArgs<typeof PolarRadiusAxis, 'chart'>
  /** A radar series: recharts' `Radar`. */
  Radar: WithBoundArgs<typeof Radar, 'chart'>
  /** A radial bar series: recharts' `RadialBar`. */
  RadialBar: WithBoundArgs<typeof RadialBar, 'chart'>
  /** The tooltip: shadcn's `ChartTooltip`. */
  ChartTooltip: WithBoundArgs<typeof ChartTooltip, 'chart'>
  /** The legend: shadcn's `ChartLegend`. */
  ChartLegend: WithBoundArgs<typeof ChartLegend, 'chart'>
}

export interface PolarChartSignature {
  Args: {
    /** The rows to draw. */
    data: readonly unknown[]
    /** The space around the chart's ring. Default 5 on every side; given, a side left out is 0. */
    margin?: Margin
    /** The ring's centre: pixels, or a percentage of the chart's size. Default `50%`. */
    cx?: number | string
    cy?: number | string
    /** The ring's radii: pixels, or a percentage of the largest that fits. Default 0 and `80%`. */
    innerRadius?: number | string
    outerRadius?: number | string
    /**
     * Where the angle axis starts and ends, in degrees counter-clockwise from 3 o'clock. A radar
     * chart's default is 90 to -270 (from 12 o'clock, clockwise); a radial bar chart's 0 to 360.
     */
    startAngle?: number
    endAngle?: number
    /** How stacked radial bars stack: `none` (default), `expand` (to 100%), `sign`… */
    stackOffset?: StackOffset
    /** The space between radial bar bands' bars and the band's edge. Default `10%`. */
    barCategoryGap?: number | string
    /** The space between radial bars in a band. Default 4. */
    barGap?: number | string
    /** Every radial bar's width, instead of an equal share of the band. */
    barSize?: number
    maxBarSize?: number
    /**
     * Keyboard access and a screen reader role: the chart takes focus, and the arrow keys move
     * the tooltip between rows. Default true, as recharts 3's.
     */
    accessibilityLayer?: boolean
    /** A fixed size, in pixels. Without both, the chart fills its container and follows it. */
    width?: number
    height?: number
    /** The size to draw before the container has been measured. */
    initialDimension?: { width: number; height: number }
    /** The svg's `<title>` and `<desc>`, for a screen reader. */
    title?: string
    desc?: string
    /** The config, from `ChartContainer` (or your own, for a chart outside one). */
    config?: ChartConfig
    /** Set by `ChartContainer`: the chart is inside one, which is what its harness finds. */
    inContainer?: boolean
    /** The chart's name, for its harness, outside a `ChartContainer`. */
    name?: string
    /** Set by `RadarChart` and `RadialBarChart`. */
    chartName?: PolarChartName
  }
  Blocks: {
    /** The chart's parts. The block renders inside the chart's `<svg>`, so it can hold `<defs>`. */
    default: [PolarChartParts]
  }
  Element: HTMLDivElement
}

interface SurfaceSignature {
  Args: { chart: PolarChart }
  Blocks: { default: [] }
  Element: HTMLDivElement
}

/** The layers of the grid and the series, from the back to the front. */
const SeriesLayers: TOC<{ Args: { chart: PolarChart; plot: PolarGeometry['offset'] } }> = <template>
  <g class="recharts-zIndex-layer_-100">
    {{#if @chart.grid}}
      <PolarGridMark @grid={{@chart.grid}} />
    {{/if}}
  </g>
  <g class="recharts-zIndex-layer_-50">
    {{#each @chart.radialBars as |bar|}}
      <RadialBarBackground @bar={{bar}} />
    {{/each}}
  </g>
  <PlotClip
    @id={{@chart.clipId}}
    @plot={{@plot}}
    @categories={{@chart.categoryCoordinates}}
    @ring={{@chart.ringAttribute}}
  />
  <g class="recharts-zIndex-layer_100">
    {{#each @chart.radars as |radar|}}
      <RadarMark @radar={{radar}} />
    {{/each}}
  </g>
  <g class="recharts-zIndex-layer_300">
    {{#each @chart.radialBars as |bar|}}
      <RadialBarMark @bar={{bar}} />
    {{/each}}
  </g>
</template>

/** The layers over the series: the axes, dots, cursor and labels. */
const TopLayers: TOC<{ Args: { chart: PolarChart } }> = <template>
  <g class="recharts-zIndex-layer_500">
    {{#if @chart.angleAxis}}
      <AngleAxisMark @axis={{@chart.angleAxis}} />
    {{/if}}
    {{#if @chart.radiusAxis}}
      <RadiusAxisMark @axis={{@chart.radiusAxis}} />
    {{/if}}
  </g>
  <g class="recharts-zIndex-layer_600">
    {{#each @chart.radars as |radar|}}
      <RadarDots @radar={{radar}} />
    {{/each}}
  </g>
  <g class="recharts-zIndex-layer_1100">
    <PolarCursor @cursor={{@chart.cursor}} />
  </g>
  <g class="recharts-zIndex-layer_1200">
    {{#each @chart.activeDots as |dot|}}
      <ActiveRadarDot @dot={{dot}} />
    {{/each}}
  </g>
  <g class="recharts-zIndex-layer_2000">
    {{#each @chart.labelLists as |list|}}
      <BarLabels @list={{list}} />
    {{/each}}
  </g>
</template>

/** The chart itself, at its size, with the legend and tooltip boxes over it. */
const Surface: TOC<SurfaceSignature> = <template>
  <ChartFrame
    @chart={{@chart}}
    @layout={{@chart.layout}}
    @polarChart={{@chart.chartName}}
    ...attributes
  >
    <:marks>
      {{yield}}
      {{#if @chart.geometry}}
        <SeriesLayers @chart={{@chart}} @plot={{@chart.geometry.offset}} />
        <TopLayers @chart={{@chart}} />
      {{/if}}
    </:marks>
    <:boxes>
      <LegendBox @chart={{@chart}} />
      <RowTooltip @chart={{@chart}} />
    </:boxes>
  </ChartFrame>
</template>

/** The ring's place and its bars' gaps, with recharts' defaults. */
const RING_DEFAULTS = {
  cx: '50%' as number | string,
  cy: '50%' as number | string,
  innerRadius: 0 as number | string,
  outerRadius: '80%' as number | string,
  stackOffset: 'none' as StackOffset,
  barGap: 4 as number | string,
  barCategoryGap: '10%' as number | string,
}
/** Where the angle axis runs: from 12 o'clock, clockwise, or from 3 o'clock, the other way. */
const RADAR_ANGLES = { startAngle: 90, endAngle: -270 }
const RADIAL_BAR_ANGLES = { startAngle: 0, endAngle: 360 }

export default class PolarChart
  extends ChartBase<PolarPart | ChartPart, PolarChartSignature>
  implements PolarRegistrar
{
  /** The pointer, in the chart's pixels, while it is over the chart. */
  @tracked pointer: Point | null = null

  // ---------------------------------------------------------------------------------------
  // Parts

  get gridPart(): PolarGrid | undefined {
    return this.partList.find((part): part is PolarGrid => part instanceof PolarGrid)
  }

  get angleAxisPart(): PolarAngleAxis | undefined {
    return this.partList.find((part): part is PolarAngleAxis => part instanceof PolarAngleAxis)
  }

  get radiusAxisPart(): PolarRadiusAxis | undefined {
    return this.partList.find((part): part is PolarRadiusAxis => part instanceof PolarRadiusAxis)
  }

  get radarParts(): Radar[] {
    return this.partList.filter((part): part is Radar => part instanceof Radar)
  }

  get radialBarParts(): RadialBar[] {
    return this.partList.filter((part): part is RadialBar => part instanceof RadialBar)
  }

  get seriesParts(): (Radar | RadialBar)[] {
    return this.partList.filter(
      (part): part is Radar | RadialBar => part instanceof Radar || part instanceof RadialBar,
    )
  }

  get chartName(): PolarChartName {
    return this.args.chartName ?? 'RadarChart'
  }

  get layout(): PolarLayout {
    return this.chartName === 'RadarChart' ? 'centric' : 'radial'
  }

  // ---------------------------------------------------------------------------------------
  // Layout

  @cached
  get geometry(): PolarGeometry | null {
    const size = this.size
    if (!size) return null
    const { args } = this
    const angles = this.chartName === 'RadarChart' ? RADAR_ANGLES : RADIAL_BAR_ANGLES
    return polarGeometry({
      ...withDefaults(args, RING_DEFAULTS),
      ...withDefaults(args, angles),
      chartName: this.chartName,
      layout: this.layout,
      width: size.width,
      height: size.height,
      margin: this.margin,
      legend: this.legendSettings,
      data: args.data ?? [],
      angleAxis: axisSettingsOf(this.angleAxisPart, 'angle'),
      radiusAxis: axisSettingsOf(this.radiusAxisPart, 'radius'),
      radars: this.radarParts.map(radarSettingsOf),
      radialBars: this.radialBarParts.map(radialBarSettingsOf),
      barSize: args.barSize,
      maxBarSize: args.maxBarSize,
    })
  }

  get viewBox(): PolarViewBox | null {
    return this.geometry?.viewBox ?? null
  }

  /** Where each row sits on the tooltip's axis (an angle, or a radius), for the harness. */
  get categoryCoordinates(): string {
    return (this.geometry?.tooltipTicks ?? []).map(tick => round(tick.coordinate)).join(' ')
  }

  /** The ring, for the harness: `cx cy innerRadius outerRadius startAngle endAngle`. */
  get ringAttribute(): string {
    const box = this.viewBox
    if (!box) return ''
    return [box.cx, box.cy, box.innerRadius, box.outerRadius, box.startAngle, box.endAngle]
      .map(round)
      .join(' ')
  }

  // ---------------------------------------------------------------------------------------
  // Drawing

  get grid(): DrawnPolarGrid | null {
    const { gridPart: part, geometry } = this
    return part && geometry ? drawGrid(part, geometry) : null
  }

  get angleAxis(): DrawnAngleAxis | null {
    const { angleAxisPart: part, geometry } = this
    return part && geometry ? drawAngleAxis(part, geometry) : null
  }

  get radiusAxis(): DrawnRadiusAxis | null {
    const { radiusAxisPart: part, geometry } = this
    return part && geometry ? drawRadiusAxis(part, geometry, this.chartId) : null
  }

  @cached
  get radars(): DrawnRadar[] {
    const geometry = this.geometry
    if (!geometry) return []
    return this.radarParts.flatMap((part, i) =>
      part.args.hide ? [] : [drawRadar(part, geometry.radars[i]!)],
    )
  }

  @cached
  get radialBars(): DrawnRadialBar[] {
    const geometry = this.geometry
    if (!geometry) return []
    return this.radialBarParts.flatMap((part, i) =>
      part.args.hide ? [] : [drawRadialBar(part, geometry.radialBars[i]!, this.chartId)],
    )
  }

  get labelLists(): (DrawnPolarLabelList & { series: string })[] {
    return this.radialBars.flatMap(bar => bar.labels.map(list => ({ ...list, series: bar.key })))
  }

  // ---------------------------------------------------------------------------------------
  // Tooltip

  /** The pointer's radius and angle, while it is on the ring. */
  get pointerOnRing(): { radius: number; angle: number } | null {
    const viewBox = this.viewBox
    const pointer = this.pointer
    if (!viewBox || !pointer) return null
    return inRangeOfSector(pointer, viewBox)
  }

  /** The row under the pointer, while it is on the ring. */
  protected get pointerIndex(): number | null {
    const geometry = this.geometry
    const ring = this.pointerOnRing
    if (!geometry || !ring) return null
    const { axisType, range } = geometry.tooltipAxis
    const at = this.layout === 'centric' ? ring.angle : ring.radius
    const index = activeTickIndex(at, geometry.tooltipTicks, axisType, range)
    return index >= 0 ? index : null
  }

  get activeIndex(): number | null {
    const tooltip = this.tooltipPart
    if (!this.geometry || !tooltip || tooltip.args.active === false) return null
    return this.pointer ? this.pointerIndex : this.restingIndex(tooltip)
  }

  get activeTick(): PolarTick | undefined {
    const index = this.activeIndex
    if (index === null) return undefined
    return this.geometry?.tooltipTicks.find(tick => tick.index === index)
  }

  get isTooltipActive(): boolean {
    return this.activeTick !== undefined && this.activeIndex! < (this.args.data?.length ?? 0)
  }

  /**
   * Where the tooltip points: on the active row's spoke (a radar) or ring (a radial bar chart),
   * at the pointer. Without the pointer (the keyboard, `@defaultIndex`), at the first series'
   * point on that row, or the middle of its bar.
   */
  get activeCoordinate(): Point | null {
    const { geometry, activeTick: tick, pointerOnRing, layout } = this
    if (!geometry || !tick) return null
    const { viewBox } = geometry
    if (pointerOnRing) return rowPoint(viewBox, layout, tick, pointerOnRing)
    const isShown = {
      radar: (i: number) => !this.radarParts[i]?.args.hide,
      radialBar: (i: number) => !this.radialBarParts[i]?.args.hide,
    }
    const edge = { radius: viewBox.outerRadius, angle: viewBox.startAngle }
    return seriesPoint(geometry, tick.index, isShown) ?? rowPoint(viewBox, layout, tick, edge)
  }

  get tooltipCoordinate(): Point | undefined {
    return this.activeCoordinate ?? undefined
  }

  get tooltipPayload(): TooltipPayloadItem[] {
    const tick = this.activeTick
    const tooltip = this.tooltipPart
    if (!tick || !tooltip) return []
    const row = this.args.data?.[tick.index] as Record<string, unknown> | undefined
    if (row === undefined) return []
    return tooltipEntries(this.seriesParts, row, tooltip.args.filterNull ?? true)
  }

  get tooltipLabel(): unknown {
    return this.activeTick?.value
  }

  protected override get tooltipOffset(): number {
    return this.tooltipPart?.args.offset ?? 10
  }

  get cursor(): ReturnType<typeof drawCursor> {
    const { tooltipPart: tooltip, geometry, activeTick: tick } = this
    if (!tooltip || !geometry || !tick || !this.isTooltipActive) return null
    return drawCursor(tooltip.args.cursor, geometry.viewBox, this.layout, tick)
  }

  get activeDots(): DrawnPolarDot[] {
    const { geometry, activeTick: tick } = this
    if (!tick || !geometry || !this.isTooltipActive) return []
    return this.radarParts.flatMap((part, i) =>
      drawActiveDots(part, geometry.radars[i]!, tick.index),
    )
  }

  // ---------------------------------------------------------------------------------------
  // Legend

  get legendPayload(): LegendPayloadItem[] {
    return legendEntries(this.seriesParts, this.args.data ?? [])
  }

  // ---------------------------------------------------------------------------------------
  // Events

  onMouseMove = (event: MouseEvent): void => {
    if (this.geometry) this.pointer = pointerIn(event)
  }

  onMouseLeave = (): void => {
    this.pointer = null
  }

  protected forgetPointer(): void {
    this.pointer = null
  }

  /**
   * ArrowRight moves to the next row and ArrowLeft to the previous one, as recharts 3 does in a
   * polar chart (its direction there is always left to right).
   */
  protected get stepCount(): number {
    return this.geometry?.tooltipTicks.length ?? 0
  }

  <template>
    {{#let
      (hash
        PolarGrid=(component PolarGrid chart=this)
        PolarAngleAxis=(component PolarAngleAxis chart=this)
        PolarRadiusAxis=(component PolarRadiusAxis chart=this)
        Radar=(component Radar chart=this)
        RadialBar=(component RadialBar chart=this)
        ChartTooltip=(component ChartTooltip chart=this)
        ChartLegend=(component ChartLegend chart=this)
      )
      as |parts|
    }}
      <ResponsiveBox @chart={{this}}>
        <Surface @chart={{this}} ...attributes>{{yield parts}}</Surface>
      </ResponsiveBox>
    {{/let}}
  </template>
}
