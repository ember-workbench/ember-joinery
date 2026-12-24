/**
 * An undo history of plain values: the value now, the ones before it, and the ones that undo
 * took back. Each function returns a new history.
 *
 *   let history = startHistory(createImageEdit(640, 480))
 *   history = pushHistory(history, rotateImage(history.present, 'right'))
 *   history = undoHistory(history)
 */
export interface EditHistory<T> {
  /** The values before `present`, the oldest first. */
  past: T[]
  present: T
  /** The values that undo took back, the next one first. */
  future: T[]
  /** The tag of the last push, so that steps of one action merge into one undo step. */
  tag?: string
}

/** A history that starts at `present`. */
export function startHistory<T>(present: T): EditHistory<T> {
  return { past: [], present, future: [] }
}

/**
 * The history with `next` as its value. A push with the same `tag` as the last one replaces
 * that step, so the steps of one slider or one key held down undo together. It clears redo.
 */
export function pushHistory<T>(history: EditHistory<T>, next: T, tag?: string): EditHistory<T> {
  if (next === history.present) return history
  if (tag !== undefined && tag === history.tag) {
    return { past: history.past, present: next, future: [], tag }
  }
  return { past: [...history.past, history.present], present: next, future: [], tag }
}

/** The history one step back, or the same history when there is nothing to undo. */
export function undoHistory<T>(history: EditHistory<T>): EditHistory<T> {
  const previous = history.past.at(-1)
  if (history.past.length === 0) return history
  return {
    past: history.past.slice(0, -1),
    present: previous as T,
    future: [history.present, ...history.future],
  }
}

/** The history one step forward again, or the same history when there is nothing to redo. */
export function redoHistory<T>(history: EditHistory<T>): EditHistory<T> {
  if (history.future.length === 0) return history
  const [next, ...rest] = history.future
  return { past: [...history.past, history.present], present: next as T, future: rest }
}

export function canUndo(history: EditHistory<unknown>): boolean {
  return history.past.length > 0
}

export function canRedo(history: EditHistory<unknown>): boolean {
  return history.future.length > 0
}
