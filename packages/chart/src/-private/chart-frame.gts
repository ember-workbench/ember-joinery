/*
 * The markup every chart shares, with recharts' class names: the box that measures its container,
 * the wrapper with its `<svg>`, the plot area's clip path, a dot of the caller's own, and the
 * legend and tooltip boxes over the chart.
 */
import type { TOC } from '@ember/component/template-only'
import { on } from '@ember/modifier'
import type { ComponentLike } from '@glint/template'
import type { ChartBase, ChartBaseArgs } from './chart-base.ts'
import type { DotArgs } from './parts.gts'

type AnyChart = ChartBase<object, { Args: ChartBaseArgs }>

export interface ResponsiveBoxSignature {
  Args: { chart: Pick<AnyChart, 'fixedSize' | 'size' | 'measureContainer'> }
  /** The chart at its size, once it has one. */
  Blocks: { default: [] }
}

/** recharts' ResponsiveContainer: it measures the box the chart fills. */
export const ResponsiveBox: TOC<ResponsiveBoxSignature> = <template>
  {{#if @chart.fixedSize}}
    {{! A fixed size: recharts draws the wrapper alone. }}
    {{#if @chart.size}}
      {{yield}}
    {{/if}}
  {{else}}
    <div
      class="recharts-responsive-container"
      {{! eslint-disable-next-line ember/template-no-inline-styles -- The chart must have its size without a style sheet, as in Recharts. }}
      style="width: 100%; height: 100%; min-width: 0px;"
      {{@chart.measureContainer}}
    >
      {{! eslint-disable-next-line ember/template-no-inline-styles -- The chart must have its size without a style sheet, as in Recharts. }}
      <div style="width: 0px; height: 0px; overflow: visible;">
        {{#if @chart.size}}
          {{yield}}
        {{/if}}
      </div>
    </div>
  {{/if}}
</template>

type Framed = Pick<
  AnyChart,
  | 'args'
  | 'width'
  | 'height'
  | 'viewBoxAttribute'
  | 'wrapperStyle'
  | 'accessibilityLayer'
  | 'onFocus'
  | 'onBlur'
  | 'onKeyDown'
> & { onMouseMove: (event: MouseEvent) => void; onMouseLeave: () => void }

export interface ChartFrameSignature {
  Args: {
    chart: Framed
    /** recharts' layout of the chart, for its harness. */
    layout: string
    /** A polar chart's name, for its harness. */
    polarChart?: string
  }
  Blocks: {
    /** What the `<svg>` holds: the chart's parts, then its marks. */
    marks: []
    /** The boxes over it: the legend and the tooltip. */
    boxes: []
  }
  Element: HTMLDivElement
}

/** recharts' wrapper and its `<svg>`. */
export const ChartFrame: TOC<ChartFrameSignature> = <template>
  {{! eslint-disable-next-line ember/template-no-invalid-interactive -- The pointer only shows the tooltip. The <svg> has the keyboard. }}
  <div
    class="recharts-wrapper"
    style={{@chart.wrapperStyle}}
    data-test-jn={{unless @chart.args.inContainer "chart"}}
    data-test-jn-name={{unless @chart.args.inContainer @chart.args.name}}
    data-test-jn-part="wrapper"
    data-layout={{@layout}}
    data-polar-chart={{@polarChart}}
    {{on "mousemove" @chart.onMouseMove}}
    {{on "mouseleave" @chart.onMouseLeave}}
    ...attributes
  >
    <svg
      class="recharts-surface"
      width={{@chart.width}}
      height={{@chart.height}}
      viewBox={{@chart.viewBoxAttribute}}
      {{! eslint-disable-next-line ember/template-no-inline-styles -- The chart must have its size without a style sheet, as in Recharts. }}
      style="width: 100%; height: 100%; display: block;"
      role={{if @chart.accessibilityLayer "application"}}
      tabindex={{if @chart.accessibilityLayer "0"}}
      data-test-jn-part="surface"
      {{on "focus" @chart.onFocus}}
      {{on "blur" @chart.onBlur}}
      {{on "keydown" @chart.onKeyDown}}
    >
      <title>{{@chart.args.title}}</title>
      <desc>{{@chart.args.desc}}</desc>
      {{!
        The block registers the chart's parts (and can hold <defs>). Nothing above it may read
        them, in this render or a later one: a part the block adds (inside an if, say) writes
        the registry, and Glimmer forbids writing tracked state the same render has read. So
        everything that reads them, the categories attribute included, comes after it.
      }}
      {{yield to="marks"}}
    </svg>
    {{yield to="boxes"}}
  </div>
</template>

export interface PlotClipSignature {
  Args: {
    id: string
    plot: { left: number; top: number; width: number; height: number }
    /** Where each row sits along the category axis, for the harness to point at. */
    categories?: string
    /** A polar chart's ring, for its harness. */
    ring?: string
  }
}

/** The plot area, as a clip path, which the harness reads. */
export const PlotClip: TOC<PlotClipSignature> = <template>
  <defs>
    <clipPath id={{@id}}>
      <rect
        data-test-jn-part="plot"
        data-test-jn-categories={{@categories}}
        data-test-jn-ring={{@ring}}
        x={{@plot.left}}
        y={{@plot.top}}
        height={{@plot.height}}
        width={{@plot.width}}
      ></rect>
    </clipPath>
  </defs>
</template>

export interface CustomDotSignature {
  Args: { component: ComponentLike<{ Args: DotArgs; Element: Element }>; args: DotArgs }
}

/** A dot the caller draws. */
export const CustomDot: TOC<CustomDotSignature> = <template>
  {{#let @component as |Dot|}}
    <Dot
      @cx={{@args.cx}}
      @cy={{@args.cy}}
      @r={{@args.r}}
      @index={{@args.index}}
      @value={{@args.value}}
      @payload={{@args.payload}}
      @dataKey={{@args.dataKey}}
      @stroke={{@args.stroke}}
      @strokeWidth={{@args.strokeWidth}}
      @fill={{@args.fill}}
    />
  {{/let}}
</template>

export interface LegendBoxSignature {
  Args: {
    chart: Pick<
      AnyChart,
      | 'args'
      | 'legendPart'
      | 'legendStyle'
      | 'legendContent'
      | 'legendPayload'
      | 'legendVerticalAlign'
      | 'measureLegend'
    >
  }
}

/** The legend's box, with its content. */
export const LegendBox: TOC<LegendBoxSignature> = <template>
  {{#if @chart.legendPart}}
    <div class="recharts-legend-wrapper" style={{@chart.legendStyle}} {{@chart.measureLegend}}>
      {{#let @chart.legendContent as |Content|}}
        {{! The legend's @class goes to its content only when given, so it can't override a
            class curried into the content. }}
        {{#if @chart.legendPart.args.class}}
          <Content
            @payload={{@chart.legendPayload}}
            @verticalAlign={{@chart.legendVerticalAlign}}
            @config={{@chart.args.config}}
            @class={{@chart.legendPart.args.class}}
          />
        {{else}}
          <Content
            @payload={{@chart.legendPayload}}
            @verticalAlign={{@chart.legendVerticalAlign}}
            @config={{@chart.args.config}}
          />
        {{/if}}
      {{/let}}
    </div>
  {{/if}}
</template>

export interface TooltipBoxSignature {
  Args: {
    chart: Pick<AnyChart, 'tooltipPart' | 'tooltipStyle' | 'isTooltipActive' | 'measureTooltip'>
    /** What the tooltip shows: its box is measured again when that changes. */
    shown: unknown
    /** How many entries it shows. */
    count?: number
  }
  Blocks: { default: [] }
}

/** The tooltip's box. */
export const TooltipBox: TOC<TooltipBoxSignature> = <template>
  {{#if @chart.tooltipPart}}
    <div
      class="recharts-tooltip-wrapper"
      tabindex="-1"
      style={{@chart.tooltipStyle}}
      {{@chart.measureTooltip @chart.isTooltipActive @shown @count}}
    >
      {{yield}}
    </div>
  {{/if}}
</template>

export interface RowTooltipSignature {
  Args: {
    chart: TooltipBoxSignature['Args']['chart'] &
      Pick<
        AnyChart,
        'args' | 'tooltipContent' | 'tooltipPayload' | 'tooltipCoordinate' | 'tooltipProps'
      > & { readonly tooltipLabel: unknown }
  }
}

/** The tooltip of a chart of rows: the active row's category, and an entry for each series. */
export const RowTooltip: TOC<RowTooltipSignature> = <template>
  <TooltipBox
    @chart={{@chart}}
    @shown={{@chart.tooltipLabel}}
    @count={{@chart.tooltipPayload.length}}
  >
    {{#let @chart.tooltipContent as |Content|}}
      <Content
        @active={{@chart.isTooltipActive}}
        @payload={{@chart.tooltipPayload}}
        @label={{@chart.tooltipLabel}}
        @config={{@chart.args.config}}
        @coordinate={{@chart.tooltipCoordinate}}
        @tooltip={{@chart.tooltipProps}}
      />
    {{/let}}
  </TooltipBox>
</template>
