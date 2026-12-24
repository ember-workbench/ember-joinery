import { Harness } from './harness.ts'

/** Holds the values that `the()` asserts on. It drives no component. */
class Value extends Harness {
  async of<T>(value: T): Promise<T> {
    return value
  }
}

let holder: Value | undefined

/**
 * A value as a promise with a `should`, for state a test keeps itself (a form it submitted, a
 * callback it recorded), or a value that a test computes from harness reads.
 *
 *   await the(submitted).should.eql([['name', 'Ada']])
 *
 * It takes a value, not a function: call a method first, `the(list.size())`.
 */
export function the<T>(value: T extends (...args: never[]) => unknown ? never : T): Promise<T> {
  holder ??= new Value()
  return holder.of(value as T)
}
