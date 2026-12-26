/*
 * The marks of a pie chart, a template for each: its pies, and the labels over them, with
 * recharts' class names. The chart puts them in recharts' z-index layers.
 */
import type { TOC } from '@ember/component/template-only'
import Sector from '../components/sector.gts'
import type { SectorProps } from './parts.gts'
import type { DrawnPie, DrawnPieLabel, DrawnPieLabelList, DrawnText } from './pie-drawing.ts'
import type { PolarViewBox } from './polar.ts'

export interface PieMarkSignature {
  Args: {
    pie: DrawnPie
    /** The chart's ring, which the pie's `Label`s are handed. */
    viewBox: PolarViewBox | null
    /** A sector's class: whether the tooltip shows it. */
    sectorClass: (pie: number, index: number) => string
    /** A sector's props, with whether the tooltip shows it. */
    sectorProps: (pie: number, sector: SectorProps) => SectorProps
  }
}

/** A pie: its sectors, then its labels that draw themselves. */
export const PieMark: TOC<PieMarkSignature> = <template>
  <g
    class="recharts-layer recharts-pie"
    data-test-jn-part="series"
    data-test-jn-value={{@pie.key}}
    data-series-type="pie"
    data-test-jn-points={{@pie.points}}
  >
    <g class="recharts-layer">
      {{#each @pie.sectors key="index" as |sector|}}
        <g class="recharts-layer recharts-pie-sector">
          <g class={{@sectorClass @pie.index sector.index}}>
            {{#if @pie.shape}}
              {{#let @pie.shape as |Shape|}}
                <Shape @props={{@sectorProps @pie.index sector}} @index={{sector.index}} />
              {{/let}}
            {{else}}
              <Sector @props={{@sectorProps @pie.index sector}} />
            {{/if}}
          </g>
        </g>
      {{/each}}
    </g>
    {{#if @viewBox}}
      {{#each @pie.contents as |content|}}
        {{#let content.component as |Content|}}
          <Content
            @viewBox={{@viewBox}}
            @value={{content.value}}
            @offset={{content.offset}}
            @position={{content.position}}
          />
        {{/let}}
      {{/each}}
    {{/if}}
  </g>
</template>

/** A sector's label past its edge, with the line to it. */
const SectorLabel: TOC<{ Args: { label: DrawnPieLabel } }> = <template>
  <g class="recharts-layer">
    {{#if @label.line}}
      <path
        class="recharts-curve recharts-pie-label-line"
        fill="none"
        stroke={{@label.line.stroke}}
        stroke-width={{@label.line.strokeWidth}}
        d={{@label.line.d}}
        data-test-jn-part="label-line"
      ></path>
    {{/if}}
    {{#if @label.component}}
      {{#let @label.component as |Label|}}
        <Label @props={{@label.props}} @index={{@label.index}} />
      {{/let}}
    {{else}}
      <text
        class="recharts-text recharts-pie-label-text"
        stroke="none"
        alignment-baseline="middle"
        x={{@label.props.x}}
        y={{@label.props.y}}
        text-anchor={{@label.props.textAnchor}}
        fill={{@label.props.fill}}
        data-test-jn-part="label"
      ><tspan x={{@label.props.x}} dy="0em">{{@label.text}}</tspan></text>
    {{/if}}
  </g>
</template>

/** A label on each sector. */
const LabelListTexts: TOC<{ Args: { list: DrawnPieLabelList; series: string } }> = <template>
  <g
    class="recharts-layer recharts-label-list"
    data-test-jn-part="labels"
    data-test-jn-value={{@series}}
  >
    {{#each @list.items as |item|}}
      <text
        class={{@list.class}}
        stroke={{@list.stroke}}
        font-size={{@list.fontSize}}
        fill-opacity={{@list.fillOpacity}}
        x={{item.x}}
        y={{item.y}}
        text-anchor={{item.anchor}}
        fill={{item.fill}}
        data-test-jn-part="label"
      ><tspan x={{item.x}} dy={{item.dy}}>{{item.text}}</tspan></text>
    {{/each}}
  </g>
</template>

/** A label of the pie itself. */
const OwnLabel: TOC<{ Args: { text: DrawnText } }> = <template>
  <text
    class={{@text.class}}
    font-size={{@text.fontSize}}
    x={{@text.x}}
    y={{@text.y}}
    text-anchor={{@text.anchor}}
    fill={{@text.fill}}
    data-test-jn-part="label"
  ><tspan x={{@text.x}} dy={{@text.dy}}>{{@text.text}}</tspan></text>
</template>

/** Every label of a pie, over the pies. */
export const PieLabels: TOC<{ Args: { pie: DrawnPie } }> = <template>
  {{#if @pie.labels.length}}
    <g
      class="recharts-layer recharts-pie-labels"
      data-test-jn-part="labels"
      data-test-jn-value={{@pie.key}}
    >
      {{#each @pie.labels as |label|}}
        <SectorLabel @label={{label}} />
      {{/each}}
    </g>
  {{/if}}
  {{#each @pie.labelLists as |list|}}
    <LabelListTexts @list={{list}} @series={{@pie.key}} />
  {{/each}}
  {{#each @pie.texts as |text|}}
    <OwnLabel @text={{text}} />
  {{/each}}
</template>
