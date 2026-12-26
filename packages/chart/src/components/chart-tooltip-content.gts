import { isFunction, isNumber, isString } from '@sindresorhus/is'
import Component from '@glimmer/component'
import type { TOC } from '@ember/component/template-only'
import { getComponentTemplate } from '@ember/component'
import { htmlSafe, type SafeString } from '@ember/template'
import type { ComponentLike } from '@glint/template'
import Icon, { type IconNode } from '@ember-joinery/ember/components/icon'
import { cssValue, dataKeyOf, iconParts, payloadConfig } from '../-private/config.ts'
import type {
  ChartConfig,
  ChartTooltipContentArgs,
  LabelFormatter,
  TooltipFormatter,
  TooltipFormatterSignature,
  TooltipPayloadItem,
  ValueFormatter,
} from '../types.ts'

/** How a tooltip marks each series: a square `dot`, a `line`, or a `dashed` line. */
export type ChartTooltipIndicator = 'dot' | 'line' | 'dashed'

export interface ChartTooltipContentSignature {
  Args: {
    /** Whether the tooltip is showing; the chart passes it. */
    active?: boolean
    /** The entries at the active row; the chart passes them. */
    payload?: readonly TooltipPayloadItem[]
    /** The active row's category; the chart passes it. */
    label?: unknown
    /** The chart's config; the chart passes the container's. */
    config?: ChartConfig
    /** Where the tooltip points; the chart passes it. Unused. */
    coordinate?: { x: number; y: number }
    /** The chart tooltip's own label class and formatters; the chart passes them. */
    tooltip?: ChartTooltipContentArgs['tooltip']
    /** Hides the label. */
    hideLabel?: boolean
    /** Hides each entry's indicator. */
    hideIndicator?: boolean
    /** `dot` (default), `line` or `dashed`. */
    indicator?: ChartTooltipIndicator
    /** The config or row key to name the entries by. Default each entry's name. */
    nameKey?: string
    /** The config or data key to label the tooltip by. Default the active row's category. */
    labelKey?: string
    /** Formats the label. */
    labelFormatter?: LabelFormatter
    /** Classes for the label. */
    labelClassName?: string
    /**
     * Formats each entry, in place of its indicator, name and value: a function returning its
     * text, or a component that draws it (for markup, as recharts' formatter can return).
     */
    formatter?: TooltipFormatter
    /** One indicator colour for every entry. Default each entry's `fill` (in its row) or colour. */
    color?: string
    /** Classes for the tooltip box, for use in a curried `@content`: `class="w-[150px]"`. */
    class?: string
  }
  Element: HTMLDivElement
}

interface Entry {
  key: string
  name: string
  value: string | null
  iconNode?: IconNode
  iconComponent?: ComponentLike<{ Element: Element }>
  indicatorStyle: SafeString
  /** Whether a formatter function drew the entry, and its text (which may be empty). */
  isFormatted?: boolean
  formatted?: string
  /** What the formatter component is handed. */
  custom?: Omit<TooltipFormatterSignature['Args'], 'config'>
}

function text(value: unknown): string {
  return isNumber(value) ? value.toLocaleString() : String(value)
}

/**
 * Whether a formatter is a component rather than a function: a `<template>` or a curried
 * `(component …)` is not a function at all, and a class component has a template.
 */
function isFormatterComponent(
  formatter: TooltipFormatter,
): formatter is ComponentLike<TooltipFormatterSignature> {
  return (
    !isFunction(formatter) ||
    getComponentTemplate(formatter) !== undefined ||
    /^class[\s{]/.test(Function.prototype.toString.call(formatter))
  )
}

/** An entry's text: its value at the active row, or null for none. */
function valueText(value: unknown): string | null {
  return value !== null && value !== undefined ? text(value) : null
}

/** An entry's indicator: its colour, as the variables the CSS reads. */
function indicatorStyle(color: unknown): SafeString {
  const value = cssValue(color)
  return htmlSafe(value ? `--color-bg: ${value}; --color-border: ${value};` : '')
}

/** What the formatter makes of an entry: the arguments of a component, or a function's text. */
function formattedBy(
  formatter: TooltipFormatter | undefined,
  item: TooltipPayloadItem,
  index: number,
): Pick<Entry, 'custom' | 'isFormatted' | 'formatted'> {
  const { value, name, payload } = item
  if (!formatter || value === undefined || !name) return {}
  if (isFormatterComponent(formatter)) {
    return { custom: { value: value as number | string, name, item, index, payload } }
  }
  // Its result stands in for the entry whatever it is, an empty string included, as upstream
  // renders the formatter's result whenever it calls it.
  const result = (formatter as ValueFormatter)(value, name, item, index, payload)
  return { isFormatted: true, formatted: String(result ?? '') }
}

/** The tooltip's label, where there is one. */
const Label: TOC<{ Args: { label: { text: string } | null; class?: string } }> = <template>
  {{#if @label}}
    <div class="jn-chart-tooltip-label {{@class}}" data-test-jn-part="label">
      {{@label.text}}
    </div>
  {{/if}}
</template>

/** An entry's mark: its icon, or its indicator. */
const Mark: TOC<{
  Args: { entry: Entry; indicator: ChartTooltipIndicator; isNested: boolean; hide?: boolean }
}> = <template>
  {{#if @entry.iconNode}}
    <Icon @icon={{@entry.iconNode}} />
  {{else if @entry.iconComponent}}
    <@entry.iconComponent />
  {{else}}
    {{#unless @hide}}
      <div
        class="jn-chart-tooltip-indicator"
        data-indicator={{@indicator}}
        data-nested={{if @isNested "true"}}
        style={{@entry.indicatorStyle}}
        data-test-jn-part="indicator"
      ></div>
    {{/unless}}
  {{/if}}
</template>

/** An entry's name and value. The block holds the label, where it goes beside the indicator. */
const Body: TOC<{ Args: { entry: Entry; isNested: boolean }; Blocks: { default: [] } }> = <template>
  <div class="jn-chart-tooltip-body" data-nested={{if @isNested "true" "false"}}>
    <div class="jn-chart-tooltip-names">
      {{yield}}
      <span class="jn-chart-tooltip-name" data-test-jn-part="name">{{@entry.name}}</span>
    </div>
    {{#if @entry.value}}
      <span class="jn-chart-tooltip-value" data-test-jn-part="value">{{@entry.value}}</span>
    {{/if}}
  </div>
</template>

/** An entry the formatter component draws. */
const CustomEntry: TOC<{
  Args: {
    formatter: ComponentLike<TooltipFormatterSignature> | undefined
    entry: NonNullable<Entry['custom']>
    config: ChartConfig
  }
}> = <template>
  {{#if @formatter}}
    <@formatter
      @value={{@entry.value}}
      @name={{@entry.name}}
      @item={{@entry.item}}
      @index={{@entry.index}}
      @payload={{@entry.payload}}
      @config={{@config}}
    />
  {{/if}}
</template>

/**
 * A chart tooltip's box: the active row's label, then each series with its colour, name and
 * value. shadcn's `ChartTooltipContent`; give it to a chart's tooltip as its content, with any
 * of its arguments curried in:
 *
 *   <c.ChartTooltip @content={{component ChartTooltipContent indicator="line"}} />
 *
 * It draws nothing while the tooltip is inactive or empty. It also renders on its own, given
 * `@active`, `@payload` and `@label`.
 */
export default class ChartTooltipContent extends Component<ChartTooltipContentSignature> {
  get indicator(): ChartTooltipIndicator {
    return this.args.indicator ?? 'dot'
  }

  get visible(): boolean {
    return Boolean(this.args.active && this.args.payload?.length)
  }

  get labelFormatter(): LabelFormatter | undefined {
    return this.args.tooltip?.labelFormatter ?? this.args.labelFormatter
  }

  get labelClassName(): string | undefined {
    return this.args.tooltip?.labelClassName ?? this.args.labelClassName
  }

  get formatter(): TooltipFormatter | undefined {
    return this.args.tooltip?.formatter ?? this.args.formatter
  }

  /** The formatter, when it is a component. */
  get formatterComponent(): ComponentLike<TooltipFormatterSignature> | undefined {
    const formatter = this.formatter
    return formatter && isFormatterComponent(formatter) ? formatter : undefined
  }

  get config(): ChartConfig {
    return this.args.config ?? {}
  }

  get nestLabel(): boolean {
    return (this.args.payload?.length ?? 0) === 1 && this.indicator !== 'dot'
  }

  /** The label before its formatter: the category's, or the config label of an entry's key. */
  protected labelValue(payload: readonly TooltipPayloadItem[]): unknown {
    const { labelKey, label } = this.args
    const config = this.config
    const [item] = payload
    const key = `${labelKey ?? dataKeyOf(item) ?? item?.name ?? 'value'}`
    const itemConfig = payloadConfig(config, item, key)
    if (labelKey || !isString(label)) return itemConfig?.label
    return config[label]?.label ?? label
  }

  /** The label's text, or null for none. */
  get label(): { text: string } | null {
    const { hideLabel, payload } = this.args
    const labelFormatter = this.labelFormatter
    if (hideLabel || !payload?.length) return null
    const value = this.labelValue(payload)
    if (labelFormatter) return { text: String(labelFormatter(value, payload) ?? '') }
    return value ? { text: String(value) } : null
  }

  /** The label, where it goes over the entries. */
  get boxLabel(): { text: string } | null {
    return this.nestLabel ? null : this.label
  }

  /** The label, where it goes over the name of the only entry. */
  get nestedLabel(): { text: string } | null {
    return this.nestLabel ? this.label : null
  }

  get entries(): Entry[] {
    const { payload, nameKey, color } = this.args
    const { config, formatter } = this
    return (payload ?? [])
      .filter(item => item.type !== 'none')
      .map((item, index) => {
        const key = `${nameKey ?? item.name ?? dataKeyOf(item) ?? 'value'}`
        const itemConfig = payloadConfig(config, item, key)
        return {
          key,
          name: String(itemConfig?.label ?? item.name ?? ''),
          value: valueText(item.value),
          ...iconParts(itemConfig?.icon),
          indicatorStyle: indicatorStyle(color ?? item.payload?.['fill'] ?? item.color),
          ...formattedBy(formatter, item, index),
        }
      })
  }

  <template>
    {{#if this.visible}}
      {{! Upstream's box has no data-slot; Joinery's gives it one, so the share of Tailwind's
          preflight Joinery's parts get (border-box sizing) applies outside a chart too. }}
      <div
        class="jn-chart-tooltip {{@class}}"
        data-slot="chart-tooltip"
        data-test-jn="chart-tooltip"
        data-indicator={{this.indicator}}
        ...attributes
      >
        <Label @label={{this.boxLabel}} @class={{this.labelClassName}} />
        <div class="jn-chart-tooltip-items">
          {{#each this.entries as |entry|}}
            <div
              class="jn-chart-tooltip-item"
              data-indicator={{this.indicator}}
              data-test-jn-part="item"
              data-test-jn-value={{entry.key}}
            >
              {{#if entry.custom}}
                <CustomEntry
                  @formatter={{this.formatterComponent}}
                  @entry={{entry.custom}}
                  @config={{this.config}}
                />
              {{else if entry.isFormatted}}
                {{entry.formatted}}
              {{else}}
                <Mark
                  @entry={{entry}}
                  @indicator={{this.indicator}}
                  @isNested={{this.nestLabel}}
                  @hide={{@hideIndicator}}
                />
                <Body @entry={{entry}} @isNested={{this.nestLabel}}>
                  <Label @label={{this.nestedLabel}} @class={{this.labelClassName}} />
                </Body>
              {{/if}}
            </div>
          {{/each}}
        </div>
      </div>
    {{/if}}
  </template>
}
