/*
 * recharts' PieChart, as declarative Glimmer SVG. Like the cartesian charts, it measures its box,
 * collects the parts its block registers (its pies, tooltip and legend), lays them out with
 * ./polar.ts, and draws them in recharts' layers and with recharts' class names, so shadcn's
 * chart CSS styles them as it styles recharts.
 *
 * recharts is MIT licensed; its notice is in NOTICE, and the build keeps it in the module that
 * ships this (see rollup.config.mjs).
 */
import { isNumber } from '@sindresorhus/is'
import type { TOC } from '@ember/component/template-only'
import { cached, tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import type { WithBoundArgs } from '@glint/template'
import { defaultAxis, plotArea, type Box, type Margin } from './cartesian.ts'
import { ChartBase, pointerIn } from './chart-base.ts'
import { ChartFrame, LegendBox, PlotClip, ResponsiveBox, TooltipBox } from './chart-frame.gts'
import { sortedByValue, type Point } from './chart-shared.ts'
import {
  ChartLegend,
  ChartTooltip,
  Pie,
  type ChartPart,
  type ChartRegistrar,
  type SectorProps,
} from './parts.gts'
import {
  drawPie,
  layOutPie,
  pieLegendEntries,
  type DrawnPie,
  type PieGeometry,
} from './pie-drawing.ts'
import { PieLabels, PieMark } from './pie-marks.gts'
import { PIE_DEFAULTS, inSector, percentOf, type PieSector, type PolarViewBox } from './polar.ts'
import type { ChartConfig, LegendPayloadItem, TooltipPayloadItem } from '../types.ts'

/** What a pie chart yields: its parts, each a component bound to the chart. */
export interface PieChartParts {
  /** A pie: recharts' `Pie`. */
  Pie: WithBoundArgs<typeof Pie, 'chart'>
  /** The tooltip: shadcn's `ChartTooltip`. */
  ChartTooltip: WithBoundArgs<typeof ChartTooltip, 'chart'>
  /** The legend: shadcn's `ChartLegend`. */
  ChartLegend: WithBoundArgs<typeof ChartLegend, 'chart'>
}

export interface PieChartSignature {
  Args: {
    /** The rows a pie draws when it has no `@data` of its own. */
    data?: readonly unknown[]
    /** The space around the pies. Default 5 on every side; given, a side left out is 0. */
    margin?: Margin
    /**
     * Keyboard access and a screen reader role: the chart takes focus, and the arrow keys move
     * the tooltip between sectors. Default true, as recharts 3's.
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
    /**
     * The chart's ring, which a pie's `Label` is placed against (recharts' polar options): its
     * centre, radii and angles. Default the chart's middle, 0 to `80%`, and 0° to 360°.
     */
    cx?: number | string
    cy?: number | string
    innerRadius?: number | string
    outerRadius?: number | string
    startAngle?: number
    endAngle?: number
    /** The config, from `ChartContainer` (or your own, for a chart outside one). */
    config?: ChartConfig
    /** Set by `ChartContainer`: the chart is inside one, which is what its harness finds. */
    inContainer?: boolean
    /** The chart's name, for its harness, outside a `ChartContainer`. */
    name?: string
  }
  Blocks: {
    /** The chart's parts. The block renders inside the chart's `<svg>`, so it can hold `<defs>`. */
    default: [PieChartParts]
  }
  Element: HTMLDivElement
}

/** A sector the tooltip shows: the pie's index, and the sector's. */
interface ActiveItem {
  pie: number
  index: number
}

/** Whether both are the same sector, or both none. */
function isSameItem(a: ActiveItem | null, b: ActiveItem | null): boolean {
  return a?.pie === b?.pie && a?.index === b?.index
}

interface SurfaceSignature {
  Args: { chart: PieChart }
  Blocks: { default: [] }
  Element: HTMLDivElement
}

/** The chart at its size: its pies and their labels, with the legend and tooltip boxes over it. */
const Surface: TOC<SurfaceSignature> = <template>
  <ChartFrame @chart={{@chart}} @layout="centric" ...attributes>
    <:marks>
      {{yield}}
      {{#if @chart.geometry}}
        <PlotClip @id={{@chart.clipId}} @plot={{@chart.geometry.offset}} />
        <g class="recharts-zIndex-layer_100">
          {{#each @chart.pies as |pie|}}
            <PieMark
              @pie={{pie}}
              @viewBox={{@chart.polarViewBox}}
              @sectorClass={{@chart.sectorClass}}
              @sectorProps={{@chart.sectorProps}}
            />
          {{/each}}
        </g>
        <g class="recharts-zIndex-layer_2000">
          {{#each @chart.pies as |pie|}}
            <PieLabels @pie={{pie}} />
          {{/each}}
        </g>
      {{/if}}
    </:marks>
    <:boxes>
      <LegendBox @chart={{@chart}} />
      <TooltipBox @chart={{@chart}} @shown={{@chart.tooltipKey}}>
        {{#let @chart.tooltipContent as |Content|}}
          <Content
            @active={{@chart.isTooltipActive}}
            @payload={{@chart.tooltipPayload}}
            @config={{@chart.args.config}}
            @coordinate={{@chart.tooltipCoordinate}}
            @tooltip={{@chart.tooltipProps}}
          />
        {{/let}}
      </TooltipBox>
    </:boxes>
  </ChartFrame>
</template>

export default class PieChart
  extends ChartBase<ChartPart, PieChartSignature>
  implements ChartRegistrar
{
  /** The sector under the pointer. */
  @tracked pointerItem: ActiveItem | null = null

  // ---------------------------------------------------------------------------------------
  // Parts

  get pieParts(): Pie[] {
    return this.partList.filter((part): part is Pie => part instanceof Pie)
  }

  /** A pie's rows: its own `@data`, or the chart's. */
  dataOf(pie: Pie): readonly unknown[] {
    return pie.args.data?.length ? pie.args.data : (this.args.data ?? [])
  }

  // ---------------------------------------------------------------------------------------
  // Layout

  @cached
  get geometry(): { offset: Box; pies: PieGeometry[] } | null {
    const size = this.size
    if (!size) return null
    const offset = plotArea({
      width: size.width,
      height: size.height,
      margin: this.margin,
      xAxis: defaultAxis('x', true),
      yAxis: defaultAxis('y', true),
      legend: this.legendSettings,
    })
    const pies = this.pieParts
      .filter(part => !part.args.hide)
      .map(part => layOutPie(part, this.dataOf(part), offset))
    return { offset, pies }
  }

  /** recharts' polar view box: the chart's ring, which a pie's `Label` reads. */
  get polarViewBox(): PolarViewBox | null {
    const geometry = this.geometry
    if (!geometry) return null
    const { width, height } = this
    const maxRadius = Math.min(geometry.offset.width, geometry.offset.height) / 2
    return {
      cx: percentOf(this.args.cx ?? '50%', width, width / 2),
      cy: percentOf(this.args.cy ?? '50%', height, height / 2),
      innerRadius: percentOf(this.args.innerRadius ?? 0, maxRadius, 0),
      outerRadius: percentOf(this.args.outerRadius ?? '80%', maxRadius, maxRadius * 0.8),
      startAngle: this.args.startAngle ?? 0,
      endAngle: this.args.endAngle ?? 360,
      clockWise: false,
    }
  }

  // ---------------------------------------------------------------------------------------
  // Drawing

  @cached
  get pies(): DrawnPie[] {
    const geometry = this.geometry
    if (!geometry) return []
    return geometry.pies.map((pie, index) => drawPie(pie, index, this.polarViewBox))
  }

  /** A sector's props for its shape, with whether the tooltip shows it. */
  sectorProps = (pie: number, sector: SectorProps): SectorProps => {
    const isActive = isSameItem(this.activeItem, { pie, index: sector.index })
    return isActive ? { ...sector, isActive } : sector
  }

  /** recharts wraps the sector the tooltip shows in `recharts-active-shape`. */
  sectorClass = (pie: number, index: number): string => {
    return isSameItem(this.activeItem, { pie, index })
      ? 'recharts-layer recharts-active-shape'
      : 'recharts-layer recharts-shape'
  }

  // ---------------------------------------------------------------------------------------
  // Tooltip

  /** Every sector, pie by pie, in the order the arrow keys step through them. */
  get items(): ActiveItem[] {
    return this.pies.flatMap((pie, p) =>
      pie.sectors.map(sector => ({ pie: p, index: sector.index })),
    )
  }

  get activeItem(): ActiveItem | null {
    const tooltip = this.tooltipPart
    if (!tooltip || tooltip.args.active === false) return null
    return this.pointerItem ?? this.restingItem(tooltip)
  }

  /** The sector the tooltip shows without the pointer: the keyboard's, or `@defaultIndex`. */
  protected restingItem(tooltip: ChartTooltip): ActiveItem | null {
    const { items, keyboardIndex: index } = this
    const { active, defaultIndex } = tooltip.args
    if (this.keyboardActive && index !== null) return items[index] ?? null
    if (isNumber(defaultIndex) && index === null) {
      return items.find(item => item.pie === 0 && item.index === defaultIndex) ?? null
    }
    return active === true ? (items[index ?? 0] ?? null) : null
  }

  get activeSector(): { pie: DrawnPie; sector: SectorProps; geometry: PieSector } | null {
    const item = this.activeItem
    if (!item) return null
    const pie = this.pies[item.pie]
    const sector = pie?.sectors[item.index]
    const geometry = this.geometry?.pies[item.pie]?.sectors[item.index]
    return pie && sector && geometry ? { pie, sector, geometry } : null
  }

  get isTooltipActive(): boolean {
    const active = this.activeSector
    return !!active && active.pie.part.args.tooltipType !== 'none'
  }

  /** Which sector the tooltip shows, so its box is measured again when that changes. */
  get tooltipKey(): string {
    const item = this.activeItem
    return item ? `${item.pie}:${item.index}` : ''
  }

  get tooltipPayload(): TooltipPayloadItem[] {
    const active = this.activeSector
    if (!active || !this.isTooltipActive) return []
    const { pie, sector } = active
    const args = pie.part.args
    return [
      {
        name: sector.name as string | number,
        value: sector.value,
        dataKey: args.dataKey ?? PIE_DEFAULTS.dataKey,
        color: sector.fill,
        fill: sector.fill,
        payload: sector.payload,
        type: args.tooltipType,
      },
    ]
  }

  get tooltipCoordinate(): Point | undefined {
    return this.activeSector?.geometry.tooltipPosition
  }

  // ---------------------------------------------------------------------------------------
  // Legend

  /** A legend entry for each pie's rows, as recharts' `selectPieLegend` makes them. */
  get legendPayload(): LegendPayloadItem[] {
    return sortedByValue(this.pieParts.flatMap(part => pieLegendEntries(part, this.dataOf(part))))
  }

  // ---------------------------------------------------------------------------------------
  // Events

  /** The sector under a point, the last-drawn pie's first, as the pointer finds the top one. */
  itemAt(point: Point): ActiveItem | null {
    const pies = this.geometry?.pies ?? []
    for (let p = pies.length - 1; p >= 0; p--) {
      const sector = pies[p]!.sectors.find(entry => inSector(point, entry))
      if (sector) return { pie: p, index: sector.index }
    }
    return null
  }

  onMouseMove = (event: MouseEvent): void => {
    if (!this.geometry) return
    const item = this.itemAt(pointerIn(event))
    if (!isSameItem(item, this.pointerItem)) this.pointerItem = item
  }

  onMouseLeave = (): void => {
    this.pointerItem = null
  }

  protected forgetPointer(): void {
    this.pointerItem = null
  }

  /**
   * The arrow keys step through the sectors, every pie's in turn. recharts 3's keyboard steps
   * through a cartesian chart's rows; on a pie chart it marks a sector active but shows no
   * tooltip, so Joinery's goes further.
   */
  protected get stepCount(): number {
    return this.items.length
  }

  <template>
    {{#let
      (hash
        Pie=(component Pie chart=this)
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
