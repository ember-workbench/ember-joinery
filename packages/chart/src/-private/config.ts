/*
 * Reading a chart's config, as shadcn's chart.tsx reads it.
 */
import { isFunction, isObject, isString } from '@sindresorhus/is'
import type { ComponentLike } from '@glint/template'
import type { IconNode } from '@ember-joinery/ember/components/icon'
import type { ChartConfig, ChartConfigItem, ChartIcon, DataKey } from '../types.ts'

/** The string at `key` in a record, if it has one. */
function stringAt(record: unknown, key: string): string | undefined {
  if (!isObject(record) || !(key in record)) return undefined
  const value = (record as Record<string, unknown>)[key]
  return isString(value) ? value : undefined
}

/**
 * shadcn's `getPayloadConfigFromPayload`: the config entry for a tooltip or legend item. The
 * entry is found by `key`, or by the string at `key` in the item or in its row (so
 * `nameKey="browser"` finds `chrome` in `{ browser: 'chrome' }`).
 */
export function payloadConfig(
  config: ChartConfig | undefined,
  payload: unknown,
  key: string,
): ChartConfigItem | undefined {
  if (!config || !isObject(payload)) return undefined
  const row = 'payload' in payload ? payload.payload : undefined
  const label = stringAt(payload, key) ?? stringAt(row, key) ?? key
  return label in config ? config[label] : config[key]
}

/**
 * A colour safe to write into a `style` attribute or a style sheet: one value, with nothing
 * that could end the declaration or the rule.
 */
export function cssValue(value: unknown): string | undefined {
  if (value === undefined || value === null) return undefined
  const text = String(value)
  return /[;{}<>"\\]/.test(text) ? undefined : text
}

/** An item's data key, unless it is a function, which names nothing. */
export function dataKeyOf(item: { dataKey?: DataKey } | undefined): string | number | undefined {
  const dataKey = item?.dataKey
  return isFunction(dataKey) ? undefined : dataKey
}

/** A config's icon, as what draws it: an `Icon` its node, or the caller's component. */
export function iconParts(icon: ChartIcon | undefined): {
  iconNode?: IconNode
  iconComponent?: ComponentLike<{ Element: Element }>
} {
  if (!icon) return {}
  return Array.isArray(icon)
    ? { iconNode: icon as IconNode }
    : { iconComponent: icon as ComponentLike<{ Element: Element }> }
}
