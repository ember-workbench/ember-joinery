/*
 * The chart behind AreaChart, BarChart and LineChart: recharts' CartesianChart, as declarative
 * Glimmer SVG. It measures its box (as recharts' ResponsiveContainer does), collects the parts
 * its block registers, lays them out with ./cartesian.ts, and draws them in recharts' layers and
 * with recharts' class names, so shadcn's chart CSS styles them as it styles recharts.
 *
 * recharts is MIT licensed; its notice is in NOTICE, and the build keeps it in the module that
 * ships this (see rollup.config.mjs).
 */
import { isUndefined } from '@sindresorhus/is'
import type { TOC } from '@ember/component/template-only'
import { cached, tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import { registerDestructor } from '@ember/destroyable'
import type Owner from '@ember/owner'
import { modifier } from 'ember-modifier'
import type { WithBoundArgs } from '@glint/template'
import {
  activeIndexAt,
  cartesianGeometry,
  type CartesianGeometry,
  type ChartName,
  type Layout,
  type Margin,
  type StackOffset,
} from './cartesian.ts'
import {
  axisSettingsOf,
  drawActiveDot,
  drawAxis,
  drawCursor,
  drawGrid,
  drawSeries,
  legendEntries,
  seriesSettingsOf,
  tooltipEntries,
  type DrawnAxis,
  type DrawnGrid,
  type DrawnLabel,
  type DrawnSeries,
  type SeriesPart,
  rowCoordinate,
} from './cartesian-drawing.ts'
import {
  ActiveDot,
  AreaSeries,
  AxisLabels,
  AxisLines,
  BandCursor,
  BarSeries,
  Grid,
  LabelTexts,
  LineCursor,
  LineSeries,
  SeriesDots,
} from './cartesian-marks.gts'
import { ChartBase, pointerIn } from './chart-base.ts'
import { ChartFrame, LegendBox, PlotClip, ResponsiveBox, RowTooltip } from './chart-frame.gts'
import { round, type Point } from './chart-shared.ts'
import type { DotRender } from './dots.ts'
import {
  Area,
  Bar,
  CartesianGrid,
  ChartLegend,
  ChartTooltip,
  Line,
  XAxis,
  YAxis,
  type ChartPart,
  type ChartRegistrar,
} from './parts.gts'
import type { ChartConfig, LegendPayloadItem, TooltipPayloadItem } from '../types.ts'
import { clearStringSizeCache, type TextStyle } from './text-size.ts'

/** What every cartesian chart yields: its parts, each a component bound to the chart. */
export interface CartesianChartParts {
  /** The x-axis: recharts' `XAxis`. */
  XAxis: WithBoundArgs<typeof XAxis, 'chart'>
  /** The y-axis: recharts' `YAxis`. */
  YAxis: WithBoundArgs<typeof YAxis, 'chart'>
  /** Grid lines behind the marks: recharts' `CartesianGrid`. */
  CartesianGrid: WithBoundArgs<typeof CartesianGrid, 'chart'>
  /** An area series: recharts' `Area`. */
  Area: WithBoundArgs<typeof Area, 'chart'>
  /** A bar series: recharts' `Bar`. */
  Bar: WithBoundArgs<typeof Bar, 'chart'>
  /** A line series: recharts' `Line`. */
  Line: WithBoundArgs<typeof Line, 'chart'>
  /** The tooltip: shadcn's `ChartTooltip`. */
  ChartTooltip: WithBoundArgs<typeof ChartTooltip, 'chart'>
  /** The legend: shadcn's `ChartLegend`. */
  ChartLegend: WithBoundArgs<typeof ChartLegend, 'chart'>
}

export interface CartesianChartSignature {
  Args: {
    /** The rows to draw. */
    data: readonly unknown[]
    /** `horizontal` (default): categories along x. `vertical`: categories down y. */
    layout?: Layout
    /** The space around the plot area. Default 5 on every side; given, a side left out is 0. */
    margin?: Margin
    /** How stacked series stack: `none` (default), `expand` (to 100%), `sign`, `positive`… */
    stackOffset?: StackOffset
    /** The space between bar bands' bars and the band's edge. Default `10%`. */
    barCategoryGap?: number | string
    /** The space between bars in a band. Default 4. */
    barGap?: number | string
    /** Every bar's width, instead of an equal share of the band. */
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
    /** Set by `AreaChart`, `BarChart` and `LineChart`. */
    chartName?: ChartName
  }
  Blocks: {
    /**
     * The chart's parts. The block renders inside the chart's `<svg>`, so it can also hold
     * `<defs>` (gradients the series fill with).
     */
    default: [CartesianChartParts]
  }
  Element: HTMLDivElement
}

interface SurfaceSignature {
  Args: { chart: CartesianChart }
  Blocks: { default: [] }
  Element: HTMLDivElement
}

/** The layers of the grid and the series, from the back to the front. */
const SeriesLayers: TOC<{ Args: { chart: CartesianChart; plot: CartesianGeometry['offset'] } }> =
  <template>
    <g class="recharts-zIndex-layer_-100">
      {{#if @chart.grid}}
        <Grid @grid={{@chart.grid}} />
      {{/if}}
    </g>
    <PlotClip @id={{@chart.clipId}} @plot={{@plot}} @categories={{@chart.categoryCoordinates}} />
    <g class="recharts-zIndex-layer_100">
      {{#each @chart.areas as |area|}}
        <AreaSeries @series={{area}} />
      {{/each}}
    </g>
    <g class="recharts-zIndex-layer_200">
      <BandCursor @cursor={{@chart.cursor}} />
    </g>
    <g class="recharts-zIndex-layer_300">
      {{#each @chart.bars as |bar|}}
        <BarSeries @series={{bar}} />
      {{/each}}
    </g>
    <g class="recharts-zIndex-layer_400">
      {{#each @chart.lines as |lineSeries|}}
        <LineSeries @series={{lineSeries}} />
      {{/each}}
    </g>
  </template>

/** The layers over the series: the axes, dots, cursor and labels. */
const TopLayers: TOC<{ Args: { chart: CartesianChart } }> = <template>
  <g class="recharts-zIndex-layer_500">
    {{#each @chart.axes as |axis|}}
      <AxisLines @axis={{axis}} />
    {{/each}}
  </g>
  <g class="recharts-zIndex-layer_600">
    {{#each @chart.series as |series|}}
      <SeriesDots @series={{series}} />
    {{/each}}
  </g>
  <g class="recharts-zIndex-layer_1100">
    <LineCursor @cursor={{@chart.cursor}} />
  </g>
  <g class="recharts-zIndex-layer_1200">
    {{#each @chart.activeDots as |dot|}}
      <ActiveDot @dot={{dot}} />
    {{/each}}
  </g>
  <g class="recharts-zIndex-layer_2000">
    {{#each @chart.axes as |axis|}}
      <AxisLabels @axis={{axis}} @measureTicks={{@chart.measureTicks}} />
    {{/each}}
    {{#each @chart.labelLists as |list|}}
      <LabelTexts @list={{list}} />
    {{/each}}
  </g>
</template>

/** The chart itself, at its size, with the legend and tooltip boxes over it. */
const Surface: TOC<SurfaceSignature> = <template>
  <ChartFrame @chart={{@chart}} @layout={{@chart.layout}} ...attributes>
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

export default class CartesianChart
  extends ChartBase<ChartPart, CartesianChartSignature>
  implements ChartRegistrar
{
  @tracked tickStyles: { x: TextStyle; y: TextStyle } = { x: {}, y: {} }
  /** The pointer, in the chart's pixels, while it is over the plot area. */
  @tracked pointer: Point | null = null

  /** Bumped when the page's fonts finish loading, which changes how wide tick labels are. */
  @tracked fontRevision = 0

  constructor(owner: Owner, args: CartesianChartSignature['Args']) {
    super(owner, args)
    // Tick labels are measured to drop those that would overlap, and a web font that loads
    // after the first render changes their size: measure again once it has.
    const fonts = !isUndefined(globalThis.document) ? document.fonts : undefined
    if (fonts?.addEventListener) {
      const onFontsLoaded = () => {
        clearStringSizeCache()
        this.fontRevision += 1
      }
      fonts.addEventListener('loadingdone', onFontsLoaded)
      registerDestructor(this, () => fonts.removeEventListener('loadingdone', onFontsLoaded))
    }
  }

  // ---------------------------------------------------------------------------------------
  // Parts

  get xAxisPart(): XAxis | undefined {
    return this.partList.find((part): part is XAxis => part instanceof XAxis)
  }

  get yAxisPart(): YAxis | undefined {
    return this.partList.find((part): part is YAxis => part instanceof YAxis)
  }

  get gridPart(): CartesianGrid | undefined {
    return this.partList.find((part): part is CartesianGrid => part instanceof CartesianGrid)
  }

  get seriesParts(): SeriesPart[] {
    return this.partList.filter(
      (part): part is SeriesPart =>
        part instanceof Area || part instanceof Bar || part instanceof Line,
    )
  }

  get layout(): Layout {
    return this.args.layout ?? 'horizontal'
  }

  get chartName(): ChartName {
    return this.args.chartName ?? 'ComposedChart'
  }

  // ---------------------------------------------------------------------------------------
  // Layout

  @cached
  get geometry(): CartesianGeometry | null {
    void this.fontRevision
    const size = this.size
    if (!size) return null
    const { args, layout } = this
    return cartesianGeometry({
      chartName: this.chartName,
      layout,
      width: size.width,
      height: size.height,
      margin: this.margin,
      data: args.data ?? [],
      xAxis: axisSettingsOf(this.xAxisPart, 'x', layout),
      yAxis: axisSettingsOf(this.yAxisPart, 'y', layout),
      series: this.seriesParts.map(seriesSettingsOf),
      stackOffset: args.stackOffset ?? 'none',
      barCategoryGap: args.barCategoryGap ?? '10%',
      barGap: args.barGap ?? 4,
      barSize: args.barSize,
      maxBarSize: args.maxBarSize,
      legend: this.legendSettings,
      tickStyle: this.tickStyles,
      measure: !isUndefined(globalThis.document),
    })
  }

  /** Where each row sits along the category axis, for the harness to point at. */
  get categoryCoordinates(): string {
    return (this.geometry?.categoryTicks ?? []).map(tick => round(tick.coordinate)).join(' ')
  }

  // Compared with this untracked copy, as ChartBase's measurements are with theirs.
  #tickStyles: { x: TextStyle; y: TextStyle } = { x: {}, y: {} }

  /** Reads the font the tick labels are drawn in, which the axes measure them with. */
  measureTicks = modifier((element: Element, [axis, count]: ['x' | 'y', number]) => {
    void count
    const text = element.querySelector('.recharts-cartesian-axis-tick-value')
    if (!text) return
    const style = getComputedStyle(text)
    const current = this.#tickStyles[axis]
    if (current.fontSize !== style.fontSize || current.letterSpacing !== style.letterSpacing) {
      this.#tickStyles = {
        ...this.#tickStyles,
        [axis]: { fontSize: style.fontSize, letterSpacing: style.letterSpacing },
      }
      this.tickStyles = this.#tickStyles
    }
  })

  // ---------------------------------------------------------------------------------------
  // Drawing

  get grid(): DrawnGrid | null {
    const part = this.gridPart
    const geometry = this.geometry
    return part && geometry ? drawGrid(part, geometry) : null
  }

  get axes(): DrawnAxis[] {
    const geometry = this.geometry
    if (!geometry) return []
    return [drawAxis(geometry.xAxis, 'xAxis'), drawAxis(geometry.yAxis, 'yAxis')].filter(
      axis => axis !== null,
    )
  }

  @cached
  get series(): DrawnSeries[] {
    const geometry = this.geometry
    if (!geometry) return []
    return this.seriesParts.map((part, i) => drawSeries(part, geometry.series[i]!, this.layout))
  }

  get areas(): DrawnSeries[] {
    return this.series.filter(series => series.type === 'area')
  }

  get bars(): DrawnSeries[] {
    return this.series.filter(series => series.type === 'bar')
  }

  get lines(): DrawnSeries[] {
    return this.series.filter(series => series.type === 'line')
  }

  get labelLists(): (DrawnLabel & { series: string })[] {
    return this.series.flatMap(series =>
      series.labels.map(list => ({ ...list, series: series.key })),
    )
  }

  // ---------------------------------------------------------------------------------------
  // Tooltip

  get activeIndex(): number | null {
    const geometry = this.geometry
    const tooltip = this.tooltipPart
    if (!geometry || !tooltip || tooltip.args.active === false) return null
    const pointer = this.pointer
    if (!pointer) return this.restingIndex(tooltip)
    return activeIndexAt(
      geometry.categoryTicks,
      this.layout === 'horizontal' ? pointer.x : pointer.y,
    )
  }

  get isTooltipActive(): boolean {
    return this.activeIndex !== null && this.activeIndex < (this.args.data?.length ?? 0)
  }

  /** Where the tooltip points: see `rowCoordinate`. */
  get activeCoordinate(): Point | null {
    const { geometry, activeIndex: index, layout, pointer } = this
    if (!geometry || index === null) return null
    return rowCoordinate({ index, pointer, geometry, layout, size: this.size! })
  }

  get tooltipCoordinate(): Point | undefined {
    return this.activeCoordinate ?? undefined
  }

  get tooltipPayload(): TooltipPayloadItem[] {
    const index = this.activeIndex
    const tooltip = this.tooltipPart
    if (index === null || !tooltip) return []
    const datum = this.args.data?.[index] as Record<string, unknown> | undefined
    if (datum === undefined) return []
    return tooltipEntries(this.seriesParts, datum, tooltip.args.filterNull ?? true)
  }

  get tooltipLabel(): unknown {
    const index = this.activeIndex
    const geometry = this.geometry
    if (index === null || !geometry) return undefined
    return geometry.categoryTicks.find(tick => tick.index === index)?.value
  }

  get cursor(): ReturnType<typeof drawCursor> {
    const { tooltipPart: tooltip, geometry, activeCoordinate: at, layout } = this
    if (!tooltip || !geometry || !at || !this.isTooltipActive) return null
    const isBand = this.chartName === 'BarChart'
    return drawCursor({ cursor: tooltip.args.cursor, geometry, layout, at, isBand })
  }

  get activeDots(): DotRender[] {
    const index = this.activeIndex
    const geometry = this.geometry
    if (index === null || !geometry || !this.isTooltipActive) return []
    return this.seriesParts
      .map((part, i) => drawActiveDot(part, geometry.series[i]!, index))
      .filter(dot => dot !== null)
  }

  // ---------------------------------------------------------------------------------------
  // Legend

  get legendPayload(): LegendPayloadItem[] {
    return legendEntries(this.seriesParts)
  }

  // ---------------------------------------------------------------------------------------
  // Events

  onMouseMove = (event: MouseEvent): void => {
    const geometry = this.geometry
    if (!geometry) return
    const { x, y } = pointerIn(event)
    const { left, top, width, height } = geometry.offset
    const inside = x >= left && x <= left + width && y >= top && y <= top + height
    this.pointer = inside ? { x, y } : null
  }

  onMouseLeave = (): void => {
    this.pointer = null
  }

  protected forgetPointer(): void {
    this.pointer = null
  }

  protected get stepCount(): number {
    return this.geometry?.categoryTicks.length ?? 0
  }

  /**
   * ArrowRight moves to the next row and ArrowLeft to the previous one, the other way on a
   * reversed category axis, as recharts 3 does in a horizontal chart. In a vertical chart
   * recharts' keyboardEventsMiddleware flips every move (its direction there is never
   * 'left-to-right'), so its ArrowRight goes up to the previous row; Joinery's goes down to
   * the next, as in a horizontal chart. The guide's Keyboard interactions section says so.
   */
  protected override get stepDirection(): 1 | -1 {
    const geometry = this.geometry
    const axis = this.layout === 'horizontal' ? geometry?.xAxis : geometry?.yAxis
    return axis?.settings.reversed ? -1 : 1
  }

  <template>
    {{#let
      (hash
        XAxis=(component XAxis chart=this)
        YAxis=(component YAxis chart=this)
        CartesianGrid=(component CartesianGrid chart=this)
        Area=(component Area chart=this)
        Bar=(component Bar chart=this)
        Line=(component Line chart=this)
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
