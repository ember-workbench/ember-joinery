/*
 * The marks of a cartesian chart, a template for each: its grid, series, axes, dots, cursor and
 * labels, with recharts' class names. The chart puts them in recharts' z-index layers.
 */
import type { TOC } from '@ember/component/template-only'
import type { ModifierLike } from '@glint/template'
import Rectangle from '../components/rectangle.gts'
import type {
  drawCursor,
  DrawnAxis,
  DrawnGrid,
  DrawnGridLine,
  DrawnLabel,
  DrawnSeries,
} from './cartesian-drawing.ts'
import { CustomDot } from './chart-frame.gts'
import type { DotRender } from './dots.ts'

/** The grid's lines in one direction. */
const GridLines: TOC<{
  Args: { lines: readonly DrawnGridLine[]; direction: 'horizontal' | 'vertical' }
}> = <template>
  {{#if @lines.length}}
    <g class="recharts-cartesian-grid-{{@direction}}">
      {{#each @lines as |gridLine|}}
        <line
          stroke={{gridLine.stroke}}
          fill="none"
          stroke-dasharray={{gridLine.dash}}
          x1={{gridLine.x1}}
          y1={{gridLine.y1}}
          x2={{gridLine.x2}}
          y2={{gridLine.y2}}
          data-test-jn-part="grid-line"
          data-test-jn-value={{@direction}}
        ></line>
      {{/each}}
    </g>
  {{/if}}
</template>

/** The lines behind the marks. */
export const Grid: TOC<{ Args: { grid: DrawnGrid } }> = <template>
  <g class="recharts-cartesian-grid" data-test-jn-part="grid">
    <GridLines @lines={{@grid.horizontal}} @direction="horizontal" />
    <GridLines @lines={{@grid.vertical}} @direction="vertical" />
  </g>
</template>

/** An area, and the line along its top. */
export const AreaSeries: TOC<{ Args: { series: DrawnSeries } }> = <template>
  <g
    class="recharts-layer recharts-area"
    data-test-jn-part="series"
    data-test-jn-value={{@series.key}}
    data-series-type="area"
    data-test-jn-points={{@series.points}}
  >
    <g class="recharts-layer">
      {{#if @series.areaPath}}
        <path
          class="recharts-curve recharts-area-area"
          stroke-width={{@series.strokeWidth}}
          fill={{@series.fill}}
          fill-opacity={{@series.fillOpacity}}
          stroke="none"
          d={{@series.areaPath}}
        ></path>
      {{/if}}
      {{#if @series.curvePath}}
        <path
          class="recharts-curve recharts-area-curve"
          stroke-width={{@series.strokeWidth}}
          fill="none"
          stroke={{@series.stroke}}
          stroke-dasharray={{@series.strokeDasharray}}
          d={{@series.curvePath}}
        ></path>
      {{/if}}
    </g>
  </g>
</template>

/** A series of bars. */
export const BarSeries: TOC<{ Args: { series: DrawnSeries } }> = <template>
  <g
    class="recharts-layer recharts-bar"
    data-test-jn-part="series"
    data-test-jn-value={{@series.key}}
    data-series-type="bar"
    data-test-jn-points={{@series.points}}
  >
    <g class="recharts-layer recharts-bar-rectangles">
      <g class="recharts-layer">
        {{#each @series.bars as |rectangle|}}
          <g class="recharts-layer recharts-bar-rectangle">
            <g class="recharts-layer recharts-inactive-bar">
              {{#if @series.shape}}
                {{#let @series.shape as |Shape|}}
                  <Shape @props={{rectangle}} @index={{rectangle.index}} />
                {{/let}}
              {{else}}
                <Rectangle @props={{rectangle}} />
              {{/if}}
            </g>
          </g>
        {{/each}}
      </g>
    </g>
  </g>
</template>

/** A line through the points. */
export const LineSeries: TOC<{ Args: { series: DrawnSeries } }> = <template>
  <g
    class="recharts-layer recharts-line"
    data-test-jn-part="series"
    data-test-jn-value={{@series.key}}
    data-series-type="line"
    data-test-jn-points={{@series.points}}
  >
    <g class="recharts-layer recharts-shape">
      {{#if @series.curvePath}}
        <path
          class="recharts-curve recharts-line-curve"
          stroke={{@series.stroke}}
          stroke-width={{@series.strokeWidth}}
          stroke-dasharray={{@series.strokeDasharray}}
          fill="none"
          d={{@series.curvePath}}
        ></path>
      {{/if}}
    </g>
  </g>
</template>

/** An axis's line and its tick marks. */
export const AxisLines: TOC<{ Args: { axis: DrawnAxis } }> = <template>
  <g
    class="recharts-layer recharts-cartesian-axis recharts-{{@axis.kind}} {{@axis.kind}}"
    data-test-jn-part={{@axis.kind}}
  >
    {{#if @axis.line}}
      <line
        class="recharts-cartesian-axis-line"
        stroke={{@axis.line.stroke}}
        fill="none"
        x1={{@axis.line.x1}}
        y1={{@axis.line.y1}}
        x2={{@axis.line.x2}}
        y2={{@axis.line.y2}}
      ></line>
    {{/if}}
    <g class="recharts-cartesian-axis-ticks recharts-{{@axis.kind}}-ticks">
      <g class="recharts-cartesian-axis-tick-lines recharts-{{@axis.kind}}-tick-lines">
        {{#each @axis.ticks as |tick|}}
          <g class="recharts-layer recharts-cartesian-axis-tick">
            {{#if tick.tickLine}}
              <line
                class="recharts-cartesian-axis-tick-line"
                stroke={{tick.tickLine.stroke}}
                fill="none"
                x1={{tick.tickLine.x1}}
                y1={{tick.tickLine.y1}}
                x2={{tick.tickLine.x2}}
                y2={{tick.tickLine.y2}}
              ></line>
            {{/if}}
          </g>
        {{/each}}
      </g>
    </g>
  </g>
</template>

/** An axis's tick labels. */
export const AxisLabels: TOC<{
  Args: {
    axis: DrawnAxis
    measureTicks: ModifierLike<{ Element: Element; Args: { Positional: ['x' | 'y', number] } }>
  }
}> = <template>
  {{#if @axis.showLabels}}
    <g
      class="recharts-cartesian-axis-tick-labels recharts-{{@axis.kind}}-tick-labels"
      data-test-jn-part="{{@axis.kind}}-labels"
      {{@measureTicks @axis.axisKey @axis.ticks.length}}
    >
      {{#each @axis.ticks as |tick|}}
        <g class="recharts-layer recharts-cartesian-axis-tick-label">
          <text
            class="recharts-text recharts-cartesian-axis-tick-value"
            stroke="none"
            x={{tick.label.x}}
            y={{tick.label.y}}
            text-anchor={{@axis.textAnchor}}
            fill={{@axis.fill}}
            data-test-jn-part="tick"
          ><tspan x={{tick.label.x}} dy={{@axis.dy}}>{{tick.text}}</tspan></text>
        </g>
      {{/each}}
    </g>
  {{/if}}
</template>

/** A series' labels. */
export const LabelTexts: TOC<{ Args: { list: DrawnLabel & { series: string } } }> = <template>
  <g
    class="recharts-layer recharts-label-list"
    data-test-jn-part="labels"
    data-test-jn-value={{@list.series}}
  >
    {{#each @list.items as |item|}}
      <text
        class={{@list.class}}
        x={{item.x}}
        y={{item.y}}
        text-anchor={{item.anchor}}
        fill={{item.fill}}
        fill-opacity={{@list.fillOpacity}}
        stroke={{@list.stroke}}
        font-size={{@list.fontSize}}
        data-test-jn-part="label"
      ><tspan x={{item.x}} dy={{item.dy}}>{{item.text}}</tspan></text>
    {{/each}}
  </g>
</template>

/** The dots of an area or a line. */
export const SeriesDots: TOC<{ Args: { series: DrawnSeries } }> = <template>
  {{#if @series.dots.length}}
    <g
      class="recharts-layer recharts-{{@series.type}}-dots"
      data-test-jn-part="dots"
      data-test-jn-value={{@series.key}}
    >
      {{#each @series.dots as |dot|}}
        {{#if dot.component}}
          <CustomDot @component={{dot.component}} @args={{dot.args}} />
        {{else}}
          <circle
            class="recharts-dot recharts-{{@series.type}}-dot {{dot.attrs.class}}"
            r={{dot.attrs.r}}
            stroke={{dot.attrs.stroke}}
            stroke-width={{dot.attrs.strokeWidth}}
            fill={{dot.attrs.fill}}
            cx={{dot.args.cx}}
            cy={{dot.args.cy}}
          ></circle>
        {{/if}}
      {{/each}}
    </g>
  {{/if}}
</template>

/** A series' dot at the active row. */
export const ActiveDot: TOC<{ Args: { dot: DotRender } }> = <template>
  <g class="recharts-layer recharts-active-dot" data-test-jn-part="active-dot">
    {{#if @dot.component}}
      <CustomDot @component={{@dot.component}} @args={{@dot.args}} />
    {{else}}
      <circle
        class="recharts-dot {{@dot.attrs.class}}"
        cx={{@dot.args.cx}}
        cy={{@dot.args.cy}}
        r={{@dot.attrs.r}}
        fill={{@dot.attrs.fill}}
        stroke-width={{@dot.attrs.strokeWidth}}
        stroke={{@dot.attrs.stroke}}
      ></circle>
    {{/if}}
  </g>
</template>

type Cursor = { cursor: ReturnType<typeof drawCursor> }

/** A bar chart's cursor: the band of the active row, under the bars. */
export const BandCursor: TOC<{ Args: Cursor }> = <template>
  {{#if @cursor.isRectangle}}
    <path
      class="recharts-rectangle recharts-tooltip-cursor"
      stroke="none"
      fill={{@cursor.fill}}
      pointer-events="none"
      d={{@cursor.d}}
      data-test-jn-part="cursor"
    ></path>
  {{/if}}
</template>

/** An area or line chart's cursor: a line through the active row, over the marks. */
export const LineCursor: TOC<{ Args: Cursor }> = <template>
  {{#if @cursor.isCurve}}
    <path
      class="recharts-curve recharts-tooltip-cursor"
      stroke={{@cursor.stroke}}
      stroke-width={{@cursor.strokeWidth}}
      fill="none"
      pointer-events="none"
      d={{@cursor.d}}
      data-test-jn-part="cursor"
    ></path>
  {{/if}}
</template>
