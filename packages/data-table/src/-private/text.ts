import { isBoolean, isNumber, isString } from '@sindresorhus/is'
import { isHTMLSafe, type SafeString } from '@ember/template'

/**
 * What a value draws as text: `null`, `undefined` and booleans draw nothing, as in React; a
 * string, a number or a safe string draws as it is, and anything else as `String(value)`.
 */
export function drawable(value: unknown): string | number | SafeString | undefined {
  if (value === null || value === undefined || isBoolean(value)) return undefined
  if (isString(value) || isNumber(value) || isHTMLSafe(value)) {
    return value as string | number | SafeString
  }
  return String(value)
}
