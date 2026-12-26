/*
 * Small helpers the charts share: numbers and texts as recharts writes them, defaults for a part's
 * arguments, and recharts' order and colours of the entries of a tooltip and a legend.
 */
import { isFunction, isNumber, isString } from '@sindresorhus/is'

export interface Size {
  width: number
  height: number
}

export interface Point {
  x: number
  y: number
}

/** The colour of a series without one: recharts' default stroke. */
export const DEFAULT_COLOR = '#3182bd'

/** The colour of a label without one: recharts' Text is grey. */
export const LABEL_FILL = '#808080'

export function num(value: number | undefined, fallback: number): number {
  return isNumber(value) && Number.isFinite(value) ? value : fallback
}

export function keyOf(dataKey: unknown): string {
  return isFunction(dataKey) ? '' : String(dataKey ?? '')
}

export function round(value: number): number {
  return Math.round(value * 1000) / 1000
}

/** The points as `x,y` pairs, for a harness. */
export function pointList(points: readonly Point[]): string {
  return points.map(point => `${round(point.x)},${round(point.y)}`).join(' ')
}

export function textOf(value: unknown): string {
  return value === null || value === undefined ? '' : String(value)
}

/** Each of the defaults, or the argument given in its place. */
export function withDefaults<D extends object>(
  args: { readonly [K in keyof D]?: D[K] | null },
  defaults: D,
): D {
  const result = { ...defaults }
  for (const key of Object.keys(defaults) as (keyof D)[]) {
    result[key] = args[key] ?? defaults[key]
  }
  return result
}

/** recharts' `getLegendItemColor`: the stroke, where there is one, else the fill. */
export function itemColor(
  stroke: string | undefined,
  fill: string | undefined,
): string | undefined {
  return stroke && stroke !== 'none' ? stroke : fill
}

/** The string at `key` in a row, if it has one. */
export function ownString(row: unknown, key: string): string | undefined {
  const value = (row as Record<string, unknown> | null | undefined)?.[key]
  return isString(value) ? value : undefined
}

function compare(a: string, b: string): number {
  if (a < b) return -1
  return a > b ? 1 : 0
}

/** recharts sorts a tooltip's entries by name. */
export function sortedByName<T extends { name?: string | number }>(items: T[]): T[] {
  return items.sort((a, b) => compare(String(a.name), String(b.name)))
}

/** recharts sorts a legend's entries by value. */
export function sortedByValue<T extends { value: string }>(items: T[]): T[] {
  return items.sort((a, b) => compare(a.value, b.value))
}
