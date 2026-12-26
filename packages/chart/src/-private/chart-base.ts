/*
 * What every chart does, whatever it draws: it collects the parts its block registers, measures
 * its box (as recharts' ResponsiveContainer does), its legend and its tooltip, places those two,
 * and steps through its rows with the arrow keys. ./chart-frame.gts draws the markup of it.
 */
import { isNumber } from '@sindresorhus/is'
import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { htmlSafe, type SafeString } from '@ember/template'
import { modifier } from 'ember-modifier'
import type { ComponentLike } from '@glint/template'
import { idFor } from '@ember-joinery/primitives/id'
import { resizeObserver } from '@ember-joinery/primitives/resize-observer'
import { PartRegistry } from '@ember-joinery/primitives/part-registry'
import { steppedIndex, tooltipTransition, tooltipTranslate, type Margin } from './cartesian.ts'
import { num, withDefaults, type Point, type Size } from './chart-shared.ts'
import { ChartLegend, ChartTooltip } from './parts.gts'
import ChartTooltipContent from '../components/chart-tooltip-content.gts'
import ChartLegendContent from '../components/chart-legend-content.gts'
import type {
  ChartConfig,
  ChartLegendContentArgs,
  ChartTooltipContentArgs,
  LegendPayloadItem,
  TooltipPayloadItem,
} from '../types.ts'

/** The arguments every chart takes. */
export interface ChartBaseArgs {
  margin?: Margin
  accessibilityLayer?: boolean
  width?: number
  height?: number
  initialDimension?: Size
  title?: string
  desc?: string
  config?: ChartConfig
  inContainer?: boolean
  name?: string
}

/** The plot area, in the chart's pixels. */
interface Plot {
  left: number
  top: number
  width: number
  height: number
}

/** A legend's place, with recharts' defaults. */
interface LegendPlace {
  verticalAlign: 'top' | 'middle' | 'bottom'
  align: 'left' | 'center' | 'right'
  layout: 'horizontal' | 'vertical'
}

const INITIAL_DIMENSION: Size = { width: -1, height: -1 }
const DEFAULT_MARGIN: Required<Margin> = { top: 5, right: 5, bottom: 5, left: 5 }
const NO_MARGIN: Required<Margin> = { top: 0, right: 0, bottom: 0, left: 0 }
const LEGEND_PLACE: LegendPlace = {
  verticalAlign: 'bottom',
  align: 'center',
  layout: 'horizontal',
}

/**
 * Calls `callback` with an element's size now, then on every resize, until it is removed. The
 * size is the element's layout size (`offsetWidth`, as a ResizeObserver reports it), not its
 * box on screen, which a CSS transform scales.
 */
function observeSize(
  context: object,
  element: HTMLElement,
  callback: (size: Size) => void,
): () => void {
  callback({ width: element.offsetWidth, height: element.offsetHeight })
  const observer = resizeObserver(context)
  const onEntry = (entry: ResizeObserverEntry) =>
    callback({ width: entry.contentRect.width, height: entry.contentRect.height })
  observer.observe(element, onEntry)
  return () => observer.unobserve(element, onEntry)
}

/** Whether a box is more than a pixel from its last measured size. */
function hasMoved(current: Size | null, next: Size): boolean {
  return (
    !current ||
    Math.abs(current.width - next.width) > 1 ||
    Math.abs(current.height - next.height) > 1
  )
}

/** The pointer in the pixels of the element it is over, whatever a CSS transform scales it by. */
export function pointerIn(event: MouseEvent): Point {
  const element = event.currentTarget as HTMLElement
  const rect = element.getBoundingClientRect()
  const scaleX = element.offsetWidth ? rect.width / element.offsetWidth : 1
  const scaleY = element.offsetHeight ? rect.height / element.offsetHeight : 1
  return { x: (event.clientX - rect.left) / scaleX, y: (event.clientY - rect.top) / scaleY }
}

/** Where a legend box sits from left to right. */
function legendX(place: LegendPlace, width: number, margin: Required<Margin>, box: Size): string {
  if (place.align === 'center' && place.layout === 'vertical') {
    return `left: ${(width - box.width) / 2}px;`
  }
  return place.align === 'right' ? `right: ${margin.right}px;` : `left: ${margin.left}px;`
}

/** Where a legend box sits from top to bottom. */
function legendY(place: LegendPlace, height: number, margin: Required<Margin>, box: Size): string {
  if (place.verticalAlign === 'middle') return `top: ${(height - box.height) / 2}px;`
  return place.verticalAlign === 'bottom' ? `bottom: ${margin.bottom}px;` : `top: ${margin.top}px;`
}

const TOOLTIP_BASE = 'pointer-events: none; position: absolute; top: 0px; left: 0px;'

/** How far recharts moves a tooltip box: beside its point, and kept inside the plot area. */
function tooltipOffsets(point: Point, offset: number, box: Size, plot: Plot): Point {
  const common = { offset, allowEscape: false, reverse: false }
  return {
    x: tooltipTranslate({
      ...common,
      coordinate: point.x,
      tooltipSize: box.width,
      viewBoxStart: plot.left,
      viewBoxSize: plot.width,
    }),
    y: tooltipTranslate({
      ...common,
      coordinate: point.y,
      tooltipSize: box.height,
      viewBoxStart: plot.top,
      viewBoxSize: plot.height,
    }),
  }
}

/** What AreaChart, PieChart, RadarChart and the others share. `P` is the parts a chart reads. */
export abstract class ChartBase<
  P extends object,
  S extends { Args: ChartBaseArgs },
> extends Component<S> {
  readonly #parts = new PartRegistry<P>()
  readonly chartId = idFor(this, 'chart')

  @tracked containerSize: Size | null = null
  @tracked legendBox: Size | null = null
  @tracked tooltipBox: Size | null = null
  @tracked keyboardIndex: number | null = null
  @tracked keyboardActive = false

  /** The chart, laid out, or null while it has no size. */
  abstract get geometry(): { offset: Plot } | null
  abstract get isTooltipActive(): boolean
  abstract get tooltipPayload(): TooltipPayloadItem[]
  abstract get tooltipCoordinate(): Point | undefined
  abstract get legendPayload(): LegendPayloadItem[]

  /** How many rows (or sectors) the arrow keys step through. */
  protected abstract get stepCount(): number
  /** Forgets the pointer, so the tooltip follows the keyboard. */
  protected abstract forgetPointer(): void

  register(part: P): void {
    this.#parts.add(part)
  }

  unregister(part: P): void {
    this.#parts.remove(part)
  }

  get partList(): readonly P[] {
    return this.#parts.items
  }

  get tooltipPart(): ChartTooltip | undefined {
    return this.partList.find((part): part is P & ChartTooltip => part instanceof ChartTooltip)
  }

  get legendPart(): ChartLegend | undefined {
    return this.partList.find((part): part is P & ChartLegend => part instanceof ChartLegend)
  }

  // ---------------------------------------------------------------------------------------
  // Size

  get fixedSize(): boolean {
    return isNumber(this.args.width) && isNumber(this.args.height)
  }

  get size(): Size | null {
    if (this.fixedSize) return { width: this.args.width!, height: this.args.height! }
    const size = this.containerSize ?? this.args.initialDimension ?? INITIAL_DIMENSION
    if (!(size.width > 0) || !(size.height > 0)) return null
    return size
  }

  get width(): number {
    return this.size?.width ?? 0
  }

  get height(): number {
    return this.size?.height ?? 0
  }

  get margin(): Required<Margin> {
    const margin = this.args.margin
    return margin ? withDefaults(margin, NO_MARGIN) : DEFAULT_MARGIN
  }

  // The measurements below compare with untracked copies: a modifier that read the tracked
  // value it sets would run again each time it set it.
  #containerSize: Size | null = null
  #legendBox: Size | null = null
  #tooltipBox: Size | null = null

  measureContainer = modifier((element: HTMLElement) =>
    observeSize(this, element, ({ width, height }) => {
      const next = { width: Math.round(width), height: Math.round(height) }
      const current = this.#containerSize
      if (!current || current.width !== next.width || current.height !== next.height) {
        this.#containerSize = next
        this.containerSize = next
      }
    }),
  )

  /** The svg's `viewBox` attribute. */
  get viewBoxAttribute(): string {
    return `0 0 ${this.width} ${this.height}`
  }

  get wrapperStyle(): SafeString {
    return htmlSafe(
      `position: relative; cursor: default; width: ${this.width}px; height: ${this.height}px;`,
    )
  }

  get clipId(): string {
    return `${this.chartId}-clip`
  }

  // ---------------------------------------------------------------------------------------
  // Tooltip

  /**
   * What the tooltip's own arguments pass to its content. They go in one object: passed one by
   * one, an argument the tooltip leaves out would reach the content as `undefined` and override
   * the one curried into it (recharts passes only the props given).
   */
  get tooltipProps(): ChartTooltipContentArgs['tooltip'] {
    const args = this.tooltipPart?.args
    return {
      labelClassName: args?.labelClassName,
      labelFormatter: args?.labelFormatter,
      formatter: args?.formatter,
    }
  }

  get tooltipContent(): ComponentLike<{ Args: ChartTooltipContentArgs }> {
    return (
      this.tooltipPart?.args.content ??
      (ChartTooltipContent as unknown as ComponentLike<{ Args: ChartTooltipContentArgs }>)
    )
  }

  /** The space between the point the tooltip shows and its box. */
  protected get tooltipOffset(): number {
    return num(this.tooltipPart?.args.offset, 10)
  }

  get tooltipVisible(): boolean {
    const box = this.tooltipBox
    return (
      this.isTooltipActive &&
      this.tooltipPayload.length > 0 &&
      !!box &&
      box.width > 0 &&
      box.height > 0
    )
  }

  /**
   * Where recharts' tooltip box goes: beside the point it shows, kept inside the plot area, and
   * hidden until it has been measured.
   */
  get tooltipStyle(): SafeString {
    const coordinate = this.tooltipCoordinate
    const plot = this.geometry?.offset
    if (!this.tooltipVisible || !coordinate || !plot) {
      return htmlSafe(`visibility: hidden; ${TOOLTIP_BASE}`)
    }
    const { x, y } = tooltipOffsets(coordinate, this.tooltipOffset, this.tooltipBox!, plot)
    const transition = tooltipTransition(this.tooltipPart!.args.isAnimationActive)
    return htmlSafe(
      `visibility: visible; ${TOOLTIP_BASE}${transition} transform: translate(${x}px, ${y}px);`,
    )
  }

  /** Measures the tooltip's box each time what it shows changes (its arguments). */
  measureTooltip = modifier((element: HTMLElement, positional: unknown[]) => {
    // Read the arguments, so the modifier runs again when they change.
    void [...positional]
    const next = { width: element.offsetWidth, height: element.offsetHeight }
    if (hasMoved(this.#tooltipBox, next)) {
      this.#tooltipBox = next
      this.tooltipBox = next
    }
  })

  /** The row the tooltip shows without the pointer: the keyboard's, or `@defaultIndex`. */
  protected restingIndex(tooltip: ChartTooltip): number | null {
    const index = this.keyboardIndex
    if (this.keyboardActive && index !== null) return index
    if (isNumber(tooltip.args.defaultIndex) && index === null) return tooltip.args.defaultIndex
    return tooltip.args.active === true ? (index ?? 0) : null
  }

  // ---------------------------------------------------------------------------------------
  // Legend

  /** The legend's measured box and place, which the plot area leaves room for. */
  protected get legendSettings(): (Size & LegendPlace) | undefined {
    const legend = this.legendPart
    const box = this.legendBox
    return legend && box ? { ...box, ...withDefaults(legend.args, LEGEND_PLACE) } : undefined
  }

  get legendVerticalAlign(): 'top' | 'middle' | 'bottom' {
    return this.legendPart?.args.verticalAlign ?? 'bottom'
  }

  get legendContent(): ComponentLike<{ Args: ChartLegendContentArgs }> {
    return (
      this.legendPart?.args.content ??
      (ChartLegendContent as unknown as ComponentLike<{ Args: ChartLegendContentArgs }>)
    )
  }

  /** Where recharts' legend box goes: across the chart's foot, or where its arguments put it. */
  get legendStyle(): SafeString {
    const { margin } = this
    const size = this.size!
    const place = withDefaults(this.legendPart!.args, LEGEND_PLACE)
    const box = this.legendBox ?? { width: 0, height: 0 }
    const width =
      place.layout === 'horizontal' ? `${size.width - margin.left - margin.right}px` : 'auto'
    const x = legendX(place, size.width, margin, box)
    const y = legendY(place, size.height, margin, box)
    return htmlSafe(`position: absolute; width: ${width}; height: auto; ${x} ${y}`)
  }

  measureLegend = modifier((element: HTMLElement) =>
    observeSize(this, element, next => {
      if (hasMoved(this.#legendBox, next)) {
        this.#legendBox = next
        this.legendBox = next
      }
    }),
  )

  // ---------------------------------------------------------------------------------------
  // Keyboard

  get accessibilityLayer(): boolean {
    return this.args.accessibilityLayer ?? true
  }

  onFocus = (): void => {
    if (!this.accessibilityLayer || this.keyboardActive) return
    if (this.keyboardIndex === null) this.keyboardIndex = 0
    this.keyboardActive = true
  }

  onBlur = (): void => {
    if (!this.accessibilityLayer) return
    this.keyboardActive = false
  }

  /** Which way ArrowRight steps: 1 to the next row, -1 to the previous one. */
  protected get stepDirection(): 1 | -1 {
    return 1
  }

  #step(current: number, key: 'ArrowRight' | 'ArrowLeft'): void {
    const step = (key === 'ArrowRight' ? 1 : -1) * this.stepDirection
    const next = steppedIndex(current, step, this.stepCount)
    if (next === null) return
    this.forgetPointer()
    this.keyboardIndex = next
    this.keyboardActive = true
  }

  /** The arrow keys step through the rows, and Enter hides or shows the tooltip. */
  onKeyDown = (event: KeyboardEvent): void => {
    if (!this.accessibilityLayer) return
    const { key } = event
    if (key !== 'ArrowRight' && key !== 'ArrowLeft' && key !== 'Enter') return
    const current = this.keyboardIndex ?? -1
    if (current < 0) return
    if (key === 'Enter') this.keyboardActive = !this.keyboardActive
    else this.#step(current, key)
  }
}
