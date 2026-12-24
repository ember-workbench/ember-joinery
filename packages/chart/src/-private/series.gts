/*
 * `<chart.Series>`: one key of a chart's config, declared in the template. It renders no DOM. It
 * adds itself to its `ChartContainer`'s registry in its constructor, and the container makes
 * its config from the declarations and `@config` (see PartRegistry in @ember-joinery/primitives).
 */
import Component from '@glimmer/component'
import type Owner from '@ember/owner'
import type { PartRegistry } from '@ember-joinery/primitives/part-registry'
import type { ChartConfig, ChartConfigItem, ChartIcon, THEMES } from '../types.ts'

export interface ChartSeriesSignature {
  Args: {
    /** The config key: the data key of a series, or a category of a pie (`chrome`). */
    key: string
    /** The label that the tooltip and the legend show. */
    label?: string
    /** The colour, as `--color-<key>` on the chart. */
    color?: string
    /** A colour for each theme, in place of `@color`: `{ light, dark }`. */
    theme?: Record<keyof typeof THEMES, string>
    /** The icon that the legend and the tooltip show in place of the swatch. */
    icon?: ChartIcon
    /** @internal The container's registry. */
    registry: PartRegistry<ChartSeries>
  }
}

/**
 * One entry of the config of its `ChartContainer`. The arguments are the fields of a
 * `ChartConfigItem`, and `@key` is its key:
 *
 *   <chart.Series @key="desktop" @label="Desktop" @color="var(--chart-1)" />
 *
 * is the entry `desktop: { label: 'Desktop', color: 'var(--chart-1)' }`.
 */
export default class ChartSeries extends Component<ChartSeriesSignature> {
  constructor(owner: Owner, args: ChartSeriesSignature['Args']) {
    super(owner, args)
    args.registry.add(this)
  }

  /** The config entry: only the fields that the arguments give. */
  get entry(): ChartConfigItem {
    const { label, color, theme, icon } = this.args
    const entry: Record<string, unknown> = {}
    if (label !== undefined) entry['label'] = label
    if (icon !== undefined) entry['icon'] = icon
    if (theme !== undefined) entry['theme'] = theme
    else if (color !== undefined) entry['color'] = color
    return entry as ChartConfigItem
  }

  override willDestroy(): void {
    super.willDestroy()
    this.args.registry.remove(this)
  }

  <template></template>
}

/** `@config` with the entry of each declaration. A declaration replaces the entry of its key. */
export function mergeConfig(
  config: ChartConfig | undefined,
  series: readonly ChartSeries[],
): ChartConfig {
  if (!series.length) return config ?? {}
  const merged: ChartConfig = { ...config }
  for (const declaration of series) merged[declaration.args.key] = declaration.entry
  return merged
}
