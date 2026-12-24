/*
 * The marks of a radar or radial bar chart, a template for each: its grid, series, axes, dots and
 * labels, with recharts' class names. The chart puts them in recharts' z-index layers.
 */
import type { TOC } from '@ember/component/template-only'
import { CustomDot } from './chart-frame.gts'
import type {
  drawCursor,
  DrawnAngleAxis,
  DrawnAngleTick,
  DrawnAxisLabel,
  DrawnPolarDot,
  DrawnPolarGrid,
  DrawnPolarLabelList,
  DrawnRadar,
  DrawnRadialBar,
  DrawnRadiusAxis,
} from './polar-drawing.ts'

/** The largest ring, filled. */
const GridBackground: TOC<{ Args: { grid: DrawnPolarGrid } }> = <template>
  {{#if @grid.background}}
    {{#if @grid.circle}}
      <circle
        stroke={{@grid.stroke}}
        fill={{@grid.background.fill}}
        fill-opacity={{@grid.fillOpacity}}
        stroke-width={{@grid.strokeWidth}}
        stroke-dasharray={{@grid.strokeDasharray}}
        class="recharts-polar-grid-concentric-circle {{@grid.class}}"
        cx={{@grid.cx}}
        cy={{@grid.cy}}
        r={{@grid.background.radius}}
      ></circle>
    {{else}}
      <path
        stroke={{@grid.stroke}}
        fill={{@grid.background.fill}}
        fill-opacity={{@grid.fillOpacity}}
        stroke-width={{@grid.strokeWidth}}
        stroke-dasharray={{@grid.strokeDasharray}}
        class="recharts-polar-grid-concentric-polygon {{@grid.class}}"
        d={{@grid.background.d}}
      ></path>
    {{/if}}
  {{/if}}
</template>

/** One ring of the grid: a circle, or a polygon through the spokes. */
const GridRing: TOC<{ Args: { grid: DrawnPolarGrid; ring: DrawnPolarGrid['rings'][number] } }> =
  <template>
    {{#if @grid.circle}}
      <circle
        stroke={{@grid.stroke}}
        fill="none"
        stroke-width={{@grid.strokeWidth}}
        stroke-dasharray={{@grid.strokeDasharray}}
        class="recharts-polar-grid-concentric-circle {{@grid.class}}"
        cx={{@grid.cx}}
        cy={{@grid.cy}}
        r={{@ring.radius}}
        data-test-jn-part="grid-ring"
        data-test-jn-value={{@ring.radius}}
      ></circle>
    {{else}}
      <path
        stroke={{@grid.stroke}}
        fill="none"
        stroke-width={{@grid.strokeWidth}}
        stroke-dasharray={{@grid.strokeDasharray}}
        class="recharts-polar-grid-concentric-polygon {{@grid.class}}"
        d={{@ring.d}}
        data-test-jn-part="grid-ring"
        data-test-jn-value={{@ring.radius}}
      ></path>
    {{/if}}
  </template>

/** The lines out from the centre. */
const GridSpokes: TOC<{ Args: { grid: DrawnPolarGrid } }> = <template>
  {{#if @grid.spokes.length}}
    <g class="recharts-polar-grid-angle">
      {{#each @grid.spokes as |spoke|}}
        <line
          stroke={{@grid.stroke}}
          stroke-width={{@grid.strokeWidth}}
          stroke-dasharray={{@grid.strokeDasharray}}
          fill={{@grid.fill}}
          class={{@grid.class}}
          x1={{spoke.x1}}
          y1={{spoke.y1}}
          x2={{spoke.x2}}
          y2={{spoke.y2}}
          data-test-jn-part="grid-spoke"
          data-test-jn-value={{spoke.angle}}
        ></line>
      {{/each}}
    </g>
  {{/if}}
</template>

/** The grid behind the marks. */
export const PolarGridMark: TOC<{ Args: { grid: DrawnPolarGrid } }> = <template>
  <g class="recharts-polar-grid" data-test-jn-part="polar-grid" data-grid-type={{@grid.gridType}}>
    <g class="recharts-polar-grid-concentric">
      <GridBackground @grid={{@grid}} />
      {{#each @grid.rings as |ring|}}
        <GridRing @grid={{@grid}} @ring={{ring}} />
      {{/each}}
    </g>
    <GridSpokes @grid={{@grid}} />
  </g>
</template>

/** The track behind each bar of a series. */
export const RadialBarBackground: TOC<{ Args: { bar: DrawnRadialBar } }> = <template>
  {{#each @bar.background as |sector|}}
    <g class="recharts-layer recharts-shape">
      <path
        fill={{sector.fill}}
        class="recharts-sector recharts-radial-bar-background-sector {{sector.class}}"
        d={{sector.d}}
        data-test-jn-part="background-sector"
      ></path>
    </g>
  {{/each}}
</template>

/** A radar's polygon, or the ring of a range radar. */
export const RadarMark: TOC<{ Args: { radar: DrawnRadar } }> = <template>
  <g
    class="recharts-layer recharts-radar {{@radar.class}}"
    data-test-jn-part="series"
    data-test-jn-value={{@radar.key}}
    data-series-type="radar"
    data-test-jn-points={{@radar.points}}
  >
    <g class="recharts-layer recharts-radar-polygon">
      {{#if @radar.range}}
        <g class="recharts-polygon">
          <path
            fill={{@radar.fill}}
            fill-opacity={{@radar.fillOpacity}}
            stroke="none"
            stroke-width={{@radar.strokeWidth}}
            d={{@radar.range.area}}
          ></path>
          {{#if @radar.range.outer}}
            <path
              fill="none"
              stroke={{@radar.stroke}}
              stroke-width={{@radar.strokeWidth}}
              d={{@radar.range.outer}}
            ></path>
            <path
              fill="none"
              stroke={{@radar.stroke}}
              stroke-width={{@radar.strokeWidth}}
              d={{@radar.range.inner}}
            ></path>
          {{/if}}
        </g>
      {{else if @radar.d}}
        <path
          fill={{@radar.fill}}
          fill-opacity={{@radar.fillOpacity}}
          stroke={{@radar.stroke}}
          stroke-width={{@radar.strokeWidth}}
          class="recharts-polygon"
          d={{@radar.d}}
        ></path>
      {{/if}}
    </g>
  </g>
</template>

/** A series of radial bars. */
export const RadialBarMark: TOC<{ Args: { bar: DrawnRadialBar } }> = <template>
  <g
    class="recharts-layer recharts-area {{@bar.class}}"
    data-test-jn-part="series"
    data-test-jn-value={{@bar.key}}
    data-series-type="radial-bar"
    data-test-jn-points={{@bar.points}}
  >
    {{#if @bar.hasBackground}}
      <g class="recharts-layer recharts-radial-bar-background"></g>
    {{/if}}
    <g class="recharts-layer recharts-radial-bar-sectors">
      {{#each @bar.sectors as |sector|}}
        <g class="recharts-layer recharts-shape">
          {{#if sector.d}}
            <path
              fill={{sector.fill}}
              fill-opacity={{sector.fillOpacity}}
              stroke={{sector.stroke}}
              stroke-width={{sector.strokeWidth}}
              class="recharts-sector recharts-radial-bar-sector"
              d={{sector.d}}
              data-test-jn-part="sector"
              data-test-jn-value={{sector.index}}
            ></path>
          {{/if}}
        </g>
      {{/each}}
    </g>
  </g>
</template>

/** The angle axis's line, round the chart. */
const AngleAxisLine: TOC<{ Args: { axis: DrawnAngleAxis } }> = <template>
  {{#if @axis.line}}
    {{#if @axis.line.circle}}
      <circle
        class="recharts-dot recharts-polar-angle-axis-line"
        fill="none"
        stroke={{@axis.stroke}}
        cx={{@axis.line.cx}}
        cy={{@axis.line.cy}}
        r={{@axis.line.r}}
      ></circle>
    {{else}}
      <path
        class="recharts-polygon recharts-polar-angle-axis-line"
        fill="none"
        stroke={{@axis.stroke}}
        d={{@axis.line.d}}
      ></path>
    {{/if}}
  {{/if}}
</template>

/** A tick of the angle axis: its mark, and its label or the caller's component. */
const AngleTick: TOC<{ Args: { axis: DrawnAngleAxis; tick: DrawnAngleTick } }> = <template>
  <g class="recharts-layer recharts-polar-angle-axis-tick">
    {{#if @tick.line}}
      <line
        class="recharts-polar-angle-axis-tick-line"
        fill="none"
        stroke={{@axis.stroke}}
        x1={{@tick.line.x1}}
        y1={{@tick.line.y1}}
        x2={{@tick.line.x2}}
        y2={{@tick.line.y2}}
      ></line>
    {{/if}}
    {{#if @axis.tickComponent}}
      {{#let @axis.tickComponent as |Tick|}}
        <Tick
          @x={{@tick.args.x}}
          @y={{@tick.args.y}}
          @textAnchor={{@tick.args.textAnchor}}
          @verticalAnchor={{@tick.args.verticalAnchor}}
          @index={{@tick.args.index}}
          @payload={{@tick.args.payload}}
          @value={{@tick.args.value}}
          @fill={{@tick.args.fill}}
          @stroke={{@tick.args.stroke}}
          @cx={{@tick.args.cx}}
          @cy={{@tick.args.cy}}
          @radius={{@tick.args.radius}}
        />
      {{/let}}
    {{else if @axis.showLabels}}
      <text
        stroke="none"
        x={{@tick.args.x}}
        y={{@tick.args.y}}
        class="recharts-text recharts-polar-angle-axis-tick-value"
        text-anchor={{@tick.args.textAnchor}}
        fill={{@axis.labelFill}}
        data-test-jn-part="tick"
      ><tspan x={{@tick.args.x}} dy={{@tick.dy}}>{{@tick.text}}</tspan></text>
    {{/if}}
  </g>
</template>

/** The axis round the chart. */
export const AngleAxisMark: TOC<{ Args: { axis: DrawnAngleAxis } }> = <template>
  <g
    class="recharts-layer recharts-polar-angle-axis angleAxis {{@axis.class}}"
    data-test-jn-part="angle-axis"
  >
    <AngleAxisLine @axis={{@axis}} />
    <g class="recharts-layer recharts-polar-angle-axis-ticks">
      {{#each @axis.ticks as |tick|}}
        <AngleTick @axis={{@axis}} @tick={{tick}} />
      {{/each}}
    </g>
  </g>
</template>

/** A label of the radius axis: the caller's component, a text along an arc, or at a point. */
const AxisLabel: TOC<{ Args: { label: DrawnAxisLabel } }> = <template>
  {{#if @label.content}}
    {{#let @label.content as |Content|}}
      <Content
        @viewBox={{@label.viewBox}}
        @value={{@label.value}}
        @offset={{@label.offset}}
        @position={{@label.position}}
      />
    {{/let}}
  {{else if @label.arc}}
    <text
      fill={{@label.fill}}
      font-size={{@label.fontSize}}
      class="recharts-radial-bar-label {{@label.class}}"
      dominant-baseline="central"
      data-test-jn-part="axis-label"
    ><defs><path id={{@label.arc.id}} d={{@label.arc.d}}></path></defs><textPath
        href="#{{@label.arc.id}}"
      >{{@label.text}}</textPath></text>
  {{else}}
    <text
      x={{@label.x}}
      y={{@label.y}}
      text-anchor={{@label.anchor}}
      fill={{@label.fill}}
      font-size={{@label.fontSize}}
      class="recharts-text recharts-label {{@label.class}}"
      data-test-jn-part="axis-label"
    ><tspan x={{@label.x}} dy={{@label.dy}}>{{@label.text}}</tspan></text>
  {{/if}}
</template>

/** The axis out from the chart's centre. */
export const RadiusAxisMark: TOC<{ Args: { axis: DrawnRadiusAxis } }> = <template>
  <g
    class="recharts-layer recharts-polar-radius-axis radiusAxis {{@axis.class}}"
    data-test-jn-part="radius-axis"
  >
    {{#if @axis.line}}
      <line
        class="recharts-polar-radius-axis-line"
        stroke={{@axis.stroke}}
        fill="none"
        x1={{@axis.line.x1}}
        y1={{@axis.line.y1}}
        x2={{@axis.line.x2}}
        y2={{@axis.line.y2}}
      ></line>
    {{/if}}
    {{#if @axis.ticks.length}}
      <g class="recharts-layer recharts-polar-radius-axis-ticks">
        {{#each @axis.ticks as |tick|}}
          <g class="recharts-layer recharts-polar-radius-axis-tick">
            <text
              transform={{tick.transform}}
              stroke="none"
              x={{tick.x}}
              y={{tick.y}}
              class="recharts-text recharts-polar-radius-axis-tick-value"
              text-anchor={{@axis.textAnchor}}
              fill={{@axis.stroke}}
              data-test-jn-part="tick"
            ><tspan x={{tick.x}} dy="0em">{{tick.text}}</tspan></text>
          </g>
        {{/each}}
      </g>
    {{/if}}
    {{#each @axis.labels as |label|}}
      <AxisLabel @label={{label}} />
    {{/each}}
  </g>
</template>

/** The dots of a radar. */
export const RadarDots: TOC<{ Args: { radar: DrawnRadar } }> = <template>
  {{#if @radar.dots.length}}
    <g
      class="recharts-layer recharts-radar-dots"
      data-test-jn-part="dots"
      data-test-jn-value={{@radar.key}}
    >
      {{#each @radar.dots as |dot|}}
        {{#if dot.component}}
          <CustomDot @component={{dot.component}} @args={{dot.args}} />
        {{else}}
          <circle
            r={{dot.attrs.r}}
            fill={{dot.attrs.fill}}
            fill-opacity={{dot.attrs.fillOpacity}}
            stroke={{dot.attrs.stroke}}
            stroke-width={{dot.attrs.strokeWidth}}
            cx={{dot.args.cx}}
            cy={{dot.args.cy}}
            class={{dot.attrs.class}}
          ></circle>
        {{/if}}
      {{/each}}
    </g>
  {{/if}}
</template>

/** A radar's dot at the active row. */
export const ActiveRadarDot: TOC<{ Args: { dot: DrawnPolarDot } }> = <template>
  <g class="recharts-layer recharts-active-dot" data-test-jn-part="active-dot">
    {{#if @dot.component}}
      <CustomDot @component={{@dot.component}} @args={{@dot.args}} />
    {{else}}
      <circle
        class={{@dot.attrs.class}}
        cx={{@dot.args.cx}}
        cy={{@dot.args.cy}}
        r={{@dot.attrs.r}}
        fill={{@dot.attrs.fill}}
        fill-opacity={{@dot.attrs.fillOpacity}}
        stroke-width={{@dot.attrs.strokeWidth}}
        stroke={{@dot.attrs.stroke}}
      ></circle>
    {{/if}}
  </g>
</template>

/** A series' labels: along each bar, or at a point. */
export const BarLabels: TOC<{ Args: { list: DrawnPolarLabelList & { series: string } } }> =
  <template>
    <g
      class="recharts-layer recharts-label-list"
      data-test-jn-part="labels"
      data-test-jn-value={{@list.series}}
    >
      {{#each @list.items as |item|}}
        {{#if item.arc}}
          <text
            fill={{item.fill}}
            class="recharts-radial-bar-label {{@list.class}}"
            font-size={{@list.fontSize}}
            dominant-baseline="central"
            data-test-jn-part="label"
          ><defs><path id={{item.arc.id}} d={{item.arc.d}}></path></defs><textPath
              href="#{{item.arc.id}}"
            >{{item.text}}</textPath></text>
        {{else}}
          <text
            x={{item.x}}
            y={{item.y}}
            text-anchor={{item.anchor}}
            fill={{item.fill}}
            font-size={{@list.fontSize}}
            class="recharts-text recharts-label {{@list.class}}"
            data-test-jn-part="label"
          ><tspan x={{item.x}} dy={{item.dy}}>{{item.text}}</tspan></text>
        {{/if}}
      {{/each}}
    </g>
  </template>

/** The cursor: the active row's spoke or ring. */
export const PolarCursor: TOC<{ Args: { cursor: ReturnType<typeof drawCursor> } }> = <template>
  {{#if @cursor}}
    <path
      class="{{@cursor.class}} recharts-tooltip-cursor"
      stroke={{@cursor.stroke}}
      stroke-width={{@cursor.strokeWidth}}
      fill="none"
      pointer-events="none"
      d={{@cursor.d}}
      data-test-jn-part="cursor"
    ></path>
  {{/if}}
</template>
